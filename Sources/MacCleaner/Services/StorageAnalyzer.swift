import Foundation

// MARK: - StorageAnalyzer

/// Splits the space used on the Data volume into categories, counting every
/// file once.
///
/// The previous breakdown measured a hand-picked list of folders per category.
/// Some overlapped (`/private/var/db` and the logs inside it, Application
/// Support and the iOS backups inside it, `/var/log` and `/private/var/log`),
/// some sat on another volume (swap, the sealed system), and everything not in
/// a list — Homebrew, hidden folders, repositories, a downloaded macOS update —
/// fell into an unexplained "Other". Here the whole volume is walked once and
/// each file goes to the deepest category folder that contains it; what cannot
/// be read is reported as such by the caller.
enum StorageAnalyzer {

    /// A folder (or file) measured on its own task. Its content belongs to
    /// `category` unless a more specific category folder lies inside it.
    struct Unit: Sendable {
        let path: String
        let category: LKey
    }

    struct Plan: Sendable {
        /// Folders that start a category, by path.
        let categoryFolders: [String: LKey]
        /// What to measure: the children of every top-level folder.
        let units: [Unit]
        /// Paths shown in Disk Analysis when a category is opened.
        let pathsByCategory: [LKey: [String]]
    }

    // MARK: Plan

    static func plan() -> Plan {
        let fm = FileManager.default
        let home = fm.homeDirectoryForCurrentUser.path

        var folders: [String: LKey] = [:]
        func assign(_ category: LKey, _ paths: [String]) {
            for path in paths { folders[path] = category }
        }
        assign(.storDocuments, ["Documents", "Desktop", "Downloads"].map { "\(home)/\($0)" })
        assign(.storPhotosVideos, ["\(home)/Pictures"])
        assign(.storMovies, ["\(home)/Movies"])
        assign(.storMusic, ["\(home)/Music"])
        assign(.storApps, ["\(home)/Applications"])
        assign(.storTrash, ["\(home)/.Trash"])
        assign(.storAppData, [
            "\(home)/Library", "\(home)/.ollama", "\(home)/.lmstudio",
            "/Library/Application Support",
        ])
        assign(.storiOSBackups, ["\(home)/Library/Application Support/MobileSync/Backup"])
        assign(.storCaches, [
            "\(home)/Library/Caches", "\(home)/.cache",
            "/Library/Caches", "/private/var/folders", "/private/tmp",
        ])
        assign(.storLogs, [
            "\(home)/Library/Logs", "/Library/Logs",
            "/private/var/log", "/private/var/db/diagnostics", "/private/var/db/uuidtext",
        ])
        assign(.storDeveloper, [
            "Library/Developer", "Library/Python", "Library/pnpm",
            ".nvm", ".pyenv", ".rbenv", ".rvm", ".gradle", ".android", ".cargo", ".rustup",
            ".pub-cache", ".nuget", ".npm", ".m2", ".dotnet", "go", ".docker", ".vscode",
            ".cocoapods", ".bun", ".yarn", ".swiftpm",
        ].map { "\(home)/\($0)" } + ["/Library/Developer"])
        // Where the user keeps repositories: code is development, wherever it is.
        assign(.storDeveloper, CleanerService.shared.developerSearchRoots())
        assign(.storPendingUpdate, ["\(DataVolume.mountPoint)/macOS Install Data"])

        // Top-level folders and the category of whatever they hold that no
        // category folder claims.
        var roots: [(path: String, category: LKey)] = [(home, .storHomeOther)]
        if fm.fileExists(atPath: "/Users/Shared") {
            roots.append(("/Users/Shared", .storHomeOther))
        }
        for folder in DataVolume.topLevelFolders() {
            let category: LKey
            switch folder.name {
            case "Applications": category = .storApps
            case "opt", "usr":   category = .storDeveloper
            default:             category = folders[folder.path] ?? .storSystem
            }
            roots.append((folder.path, category))
        }

        // One unit per child, so the work spreads over several tasks.
        var units: [Unit] = []
        var paths: [LKey: [String]] = [:]
        for root in roots {
            paths[root.category, default: []].append(root.path)
            guard let children = try? fm.contentsOfDirectory(atPath: root.path) else {
                units.append(Unit(path: root.path, category: root.category))
                continue
            }
            for name in children {
                let path = (root.path as NSString).appendingPathComponent(name)
                units.append(Unit(path: path, category: folders[path] ?? root.category))
            }
        }
        for (path, category) in folders where fm.fileExists(atPath: path) {
            paths[category, default: []].append(path)
        }
        return Plan(categoryFolders: folders, units: units,
                    pathsByCategory: paths.mapValues { Array(Set($0)).sorted() })
    }

    // MARK: Measure

    /// Bytes per category inside `unit`.
    static func measure(_ unit: Unit, plan: Plan, clones: CloneRegistry) -> [LKey: Int64] {
        var totals: [LKey: Int64] = [:]
        measure(path: unit.path, category: unit.category, plan: plan, clones: clones, into: &totals)
        return totals
    }

    private static let keys: [URLResourceKey] = [
        .totalFileAllocatedSizeKey, .fileAllocatedSizeKey, .mayShareFileContentKey,
        .isVolumeKey, .isDirectoryKey, .isSymbolicLinkKey, .isRegularFileKey,
    ]

    private static func measure(path: String, category: LKey, plan: Plan,
                                clones: CloneRegistry, into totals: inout [LKey: Int64]) {
        let url = URL(fileURLWithPath: path)
        guard let values = try? url.resourceValues(forKeys: Set(keys)) else { return }
        guard values.isDirectory == true, values.isSymbolicLink != true else {
            totals[category, default: 0] += clones.bytes(of: url, values: values)
            return
        }
        // Opening a Photos or Music library would make macOS ask for access;
        // listing a cloud folder can wait on its provider for minutes.
        if values.isVolume == true || SafetyGuard.isPrivacyGated(url)
            || SafetyGuard.isCloudFolder(path) { return }

        guard let enumerator = FileManager.default.enumerator(
            at: url, includingPropertiesForKeys: keys, options: [],
            errorHandler: { _, _ in true }   // continue past unreadable folders
        ) else { return }

        for case let child as URL in enumerator {
            if let nested = plan.categoryFolders[child.path] {
                enumerator.skipDescendants()
                measure(path: child.path, category: nested, plan: plan, clones: clones, into: &totals)
                continue
            }
            if SafetyGuard.cloudFolders.contains(child.path) {
                enumerator.skipDescendants()
                continue
            }
            guard let childValues = try? child.resourceValues(forKeys: Set(keys)) else { continue }
            if childValues.isVolume == true || SafetyGuard.isPrivacyGated(child) {
                enumerator.skipDescendants()
                continue
            }
            totals[category, default: 0] += clones.bytes(of: child, values: childValues)
        }
    }
}

// MARK: - CloneRegistry

/// Counts once, across the whole walk, data that several files share: a
/// group of APFS clones, or a file with several hard links. Every copy or name
/// reports the full size, but the blocks exist only once on disk.
final class CloneRegistry: @unchecked Sendable {
    private var seenClones = Set<UInt64>()
    private var seenLinks = Set<HardLinkID>()
    private let lock = NSLock()

    func bytes(of url: URL, values: URLResourceValues) -> Int64 {
        let allocated = Int64(values.totalFileAllocatedSize ?? values.fileAllocatedSize ?? 0)
        guard allocated > 0 else { return 0 }

        if values.isRegularFile == true, let link = HardLinkID(path: url.path) {
            lock.lock()
            defer { lock.unlock() }
            return seenLinks.insert(link).inserted ? allocated : 0
        }
        guard values.mayShareFileContent == true,
              let clone = ReclaimableSpace.cloneAttributes(path: url.path),
              clone.refCount > 1 else { return allocated }
        lock.lock()
        defer { lock.unlock() }
        return seenClones.insert(clone.cloneID).inserted ? allocated : 0
    }
}
