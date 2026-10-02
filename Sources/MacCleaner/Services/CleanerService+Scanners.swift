import Foundation
import AppKit   // NSWorkspace (application names)
import CryptoKit

// MARK: - Extra scanners
//
// Ported from mac-cleaner-cli (github.com/guhcostan/mac-cleaner-cli):
// language files, orphaned node_modules, stale git worktrees, mail
// attachments, temp files, orphaned launch agents, duplicates and large files.

extension CleanerService {

    // MARK: Shared helpers

    /// Space deleting a file or directory would give back, ignoring
    /// unreadable children. APFS clones are counted as `ReclaimableSpace`
    /// explains, not once per copy.
    func sizeOnDisk(at path: String) -> Int64 {
        ReclaimableSpace.of([path])
    }

    /// Directory extensions macOS treats as a single opaque document.
    static let bundleExtensions: Set<String> = [
        "app", "bundle", "framework", "photoslibrary", "musiclibrary", "tvlibrary",
        "fcpbundle", "logicx", "sparsebundle", "imovielibrary", "theater",
        "aplibrary", "pkg", "xcodeproj", "xcworkspace", "playground", "rtfd",
    ]

    /// Directory names never worth descending into during a user-space crawl.
    static let crawlSkipDirectories: Set<String> = [
        "node_modules", "Library", ".Trash", "Applications", "Public",
        ".git", ".svn", "DerivedData", "Pods", "vendor", "__pycache__",
        ".venv", "venv", ".tox", ".gradle", ".cargo", ".npm", ".pnpm-store",
        "target", "dist", "build", ".next", ".nuxt", "coverage",
    ]

    // MARK: - 1. Language files (.lproj)

    /// Unused `.lproj` localisation bundles inside installed applications.
    /// One item per app so the list stays readable; the item carries every
    /// removable `.lproj` folder of that app in `additionalPaths`.
    func scanLanguageFiles(options: ScanOptions) async -> [CleanableItem] {
        let fm = FileManager.default
        let keep = Set(options.keepLanguages.map { $0.lowercased() })
        var results: [CleanableItem] = []

        for root in applicationSearchPaths() {
            guard let entries = try? fm.contentsOfDirectory(atPath: root) else { continue }
            for entry in entries where entry.hasSuffix(".app") {
                let appPath = "\(root)/\(entry)"
                let resources = "\(appPath)/Contents/Resources"
                guard let contents = try? fm.contentsOfDirectory(atPath: resources) else { continue }

                var paths: [String] = []
                var bytes: Int64 = 0
                for name in contents where name.hasSuffix(".lproj") {
                    let lang = String(name.dropLast(6))          // strip ".lproj"
                    let base = lang.components(separatedBy: CharacterSet(charactersIn: "-_")).first ?? lang
                    if keep.contains(lang.lowercased()) || keep.contains(base.lowercased()) { continue }

                    let full = "\(resources)/\(name)"
                    let size = sizeOnDisk(at: full)
                    guard size > 0 else { continue }
                    paths.append(full)
                    bytes += size
                }

                guard !paths.isEmpty, bytes > 200_000 else { continue }

                let appName = (entry as NSString).deletingPathExtension
                var item = CleanableItem(
                    category: .languageFiles,
                    displayName: String(format: LanguageManager.localized(.dynLanguagesFmt), appName, paths.count),
                    path: paths[0],
                    isSafe: false
                )
                item.additionalPaths  = Array(paths.dropFirst())
                item.sizeBytes        = bytes
                item.exists           = true
                item.deleteEntireItem = true
                item.isSelected       = false
                results.append(item)
            }
        }
        return results.sorted { $0.sizeBytes > $1.sizeBytes }
    }

    // MARK: - 2. Orphaned / stale node_modules

    func scanNodeModules(options: ScanOptions) async -> [CleanableItem] {
        let cutoff = Date().addingTimeInterval(-Double(options.nodeModulesDaysOld) * 86_400)
        var found: [CleanableItem] = []
        var visited = Set<String>()

        for root in developerSearchRoots() {
            collectNodeModules(in: URL(fileURLWithPath: root),
                               depth: 0, maxDepth: 4,
                               cutoff: cutoff, visited: &visited, into: &found)
        }
        return found.sorted { $0.sizeBytes > $1.sizeBytes }
    }

    private func collectNodeModules(in dir: URL,
                                    depth: Int,
                                    maxDepth: Int,
                                    cutoff: Date,
                                    visited: inout Set<String>,
                                    into results: inout [CleanableItem]) {
        guard depth <= maxDepth else { return }
        let fm = FileManager.default
        guard let entries = try? fm.contentsOfDirectory(
            at: dir,
            includingPropertiesForKeys: [.isDirectoryKey, .contentModificationDateKey],
            options: [.skipsHiddenFiles]
        ) else { return }

        for entry in entries {
            guard (try? entry.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true else { continue }
            let name = entry.lastPathComponent

            if name == "node_modules" {
                guard visited.insert(entry.path).inserted else { continue }
                let project = dir
                let hasManifest = fm.fileExists(atPath: project.appendingPathComponent("package.json").path)
                let modified = (try? project.resourceValues(forKeys: [.contentModificationDateKey]))?
                    .contentModificationDate ?? .distantPast

                // Keep node_modules of projects that are still being worked on.
                if hasManifest && modified > cutoff { continue }

                let size = sizeOnDisk(at: entry.path)
                guard size > 1_000_000 else { continue }

                let days = Int(Date().timeIntervalSince(modified) / 86_400)
                let label = hasManifest
                    ? String(format: LanguageManager.localized(.dynIdleFmt), project.lastPathComponent, days)
                    : "\(project.lastPathComponent) (\(LanguageManager.localized(.dynOrphaned)))"
                var item = CleanableItem(
                    category: .nodeModules,
                    displayName: label,
                    path: entry.path,
                    isSafe: false
                )
                item.sizeBytes        = size
                item.exists           = true
                item.deleteEntireItem = true
                item.lastUsedDate     = modified
                item.isSelected       = false
                results.append(item)
                continue
            }

            if Self.crawlSkipDirectories.contains(name) { continue }
            if Self.bundleExtensions.contains(entry.pathExtension) { continue }
            collectNodeModules(in: entry, depth: depth + 1, maxDepth: maxDepth,
                               cutoff: cutoff, visited: &visited, into: &results)
        }
    }

    // MARK: - 3. Stale / orphaned git worktrees

    /// A linked worktree is a directory whose `.git` is a *file* pointing at
    /// `<repo>/.git/worktrees/<name>`. It is orphaned when that pointer no
    /// longer resolves, stale when nobody has touched it for N days.
    func scanGitWorktrees(options: ScanOptions) async -> [CleanableItem] {
        let cutoff = Date().addingTimeInterval(-Double(options.worktreeDaysOld) * 86_400)
        var candidates: [String: (url: URL, modified: Date, orphaned: Bool, repo: String?)] = [:]

        var roots = developerSearchRoots()
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        roots += ["\(home)/.claude/worktrees", "\(home)/.cursor/worktrees", "\(home)/.codex/worktrees"]

        for root in roots {
            crawlForWorktrees(URL(fileURLWithPath: root), depth: 0, maxDepth: 5,
                              cutoff: cutoff, into: &candidates)
        }

        var results: [CleanableItem] = []
        for (path, info) in candidates {
            let size = sizeOnDisk(at: path)
            guard size > 0 else { continue }
            let repo = info.repo.map { ($0 as NSString).lastPathComponent } ?? "unknown"
            let state = info.orphaned ? LanguageManager.localized(.dynOrphaned) : relativeAge(info.modified)
            var item = CleanableItem(
                category: .gitWorktrees,
                displayName: "\(repo)/\(info.url.lastPathComponent) — \(state)",
                path: path,
                isSafe: false
            )
            item.sizeBytes        = size
            item.exists           = true
            item.deleteEntireItem = true
            item.lastUsedDate     = info.modified
            item.isSelected       = false
            results.append(item)
        }
        return results.sorted { $0.sizeBytes > $1.sizeBytes }
    }

    private func crawlForWorktrees(_ dir: URL,
                                   depth: Int,
                                   maxDepth: Int,
                                   cutoff: Date,
                                   into out: inout [String: (url: URL, modified: Date, orphaned: Bool, repo: String?)]) {
        guard depth <= maxDepth else { return }
        let fm = FileManager.default
        let gitPath = dir.appendingPathComponent(".git")

        var gitIsDir: ObjCBool = false
        if fm.fileExists(atPath: gitPath.path, isDirectory: &gitIsDir) {
            if gitIsDir.boolValue {
                // A real repository: read its worktree registry, then stop.
                collectWorktreeRegistry(repo: dir, gitDir: gitPath, cutoff: cutoff, into: &out)
                for nested in [".claude/worktrees", ".cursor/worktrees", ".worktrees"] {
                    let url = dir.appendingPathComponent(nested)
                    if fm.fileExists(atPath: url.path) {
                        crawlForWorktrees(url, depth: depth + 1, maxDepth: maxDepth, cutoff: cutoff, into: &out)
                    }
                }
                return
            }
            consider(worktree: dir, mainRepo: nil, cutoff: cutoff, into: &out)
            return
        }

        guard let entries = try? fm.contentsOfDirectory(
            at: dir, includingPropertiesForKeys: [.isDirectoryKey], options: []
        ) else { return }

        for entry in entries {
            guard (try? entry.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true else { continue }
            let name = entry.lastPathComponent
            if name.hasPrefix(".") && ![".claude", ".cursor", ".codex", ".worktrees"].contains(name) { continue }
            if Self.crawlSkipDirectories.contains(name) { continue }
            if Self.bundleExtensions.contains(entry.pathExtension) { continue }
            crawlForWorktrees(entry, depth: depth + 1, maxDepth: maxDepth, cutoff: cutoff, into: &out)
        }
    }

    private func collectWorktreeRegistry(repo: URL,
                                         gitDir: URL,
                                         cutoff: Date,
                                         into out: inout [String: (url: URL, modified: Date, orphaned: Bool, repo: String?)]) {
        let metaDir = gitDir.appendingPathComponent("worktrees")
        let fm = FileManager.default
        guard let names = try? fm.contentsOfDirectory(atPath: metaDir.path) else { return }
        for name in names {
            let pointer = metaDir.appendingPathComponent(name).appendingPathComponent("gitdir")
            guard let raw = try? String(contentsOf: pointer, encoding: .utf8) else { continue }
            let gitFile = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !gitFile.isEmpty else { continue }
            let worktree = URL(fileURLWithPath: gitFile).deletingLastPathComponent()
            guard fm.fileExists(atPath: worktree.path) else { continue }
            consider(worktree: worktree, mainRepo: repo.path, cutoff: cutoff, into: &out)
        }
    }

    private func consider(worktree: URL,
                          mainRepo: String?,
                          cutoff: Date,
                          into out: inout [String: (url: URL, modified: Date, orphaned: Bool, repo: String?)]) {
        guard out[worktree.path] == nil else { return }
        let fm = FileManager.default
        let gitFile = worktree.appendingPathComponent(".git")
        guard let raw = try? String(contentsOf: gitFile, encoding: .utf8),
              let line = raw.components(separatedBy: .newlines)
                            .first(where: { $0.hasPrefix("gitdir:") }) else { return }

        let gitDir = line.replacingOccurrences(of: "gitdir:", with: "")
                         .trimmingCharacters(in: .whitespaces)
        let orphaned = !fm.fileExists(atPath: gitDir)
        let modified = (try? worktree.resourceValues(forKeys: [.contentModificationDateKey]))?
            .contentModificationDate ?? .distantPast

        guard orphaned || modified < cutoff else { return }

        let repo = mainRepo ?? inferMainRepo(fromGitDir: gitDir)
        out[worktree.path] = (worktree, modified, orphaned, repo)
    }

    private func inferMainRepo(fromGitDir gitDir: String) -> String? {
        guard let range = gitDir.range(of: "/.git/worktrees/", options: .backwards) else { return nil }
        return String(gitDir[gitDir.startIndex..<range.lowerBound])
    }

    private func relativeAge(_ date: Date) -> String {
        let days = Int(Date().timeIntervalSince(date) / 86_400)
        return days > 0 ? String(format: LanguageManager.localized(.dynDaysOldFmt), days) : LanguageManager.localized(.dynToday)
    }

    // MARK: - 4. Mail attachments

    /// Attachment copies Mail saves outside the message store. Removing them
    /// never touches the messages themselves.
    func scanMailAttachments() async -> [CleanableItem] {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let roots = [
            "\(home)/Library/Containers/com.apple.mail/Data/Library/Mail Downloads",
            "\(home)/Library/Mail Downloads",
            "\(home)/Library/Containers/com.apple.mail/Data/Library/Caches/Mail",
        ]
        var results: [CleanableItem] = []
        let fm = FileManager.default

        for root in roots {
            guard let entries = try? fm.contentsOfDirectory(atPath: root) else { continue }
            for entry in entries where !entry.hasPrefix(".") {
                let full = "\(root)/\(entry)"
                let size = sizeOnDisk(at: full)
                guard size > 0 else { continue }
                var item = CleanableItem(
                    category: .mailAttachments,
                    displayName: entry,
                    path: full,
                    isSafe: false
                )
                item.sizeBytes        = size
                item.exists           = true
                item.deleteEntireItem = true
                item.isSelected       = false
                results.append(item)
            }
        }
        return results.sorted { $0.sizeBytes > $1.sizeBytes }
    }

    // MARK: - 5. Temp files

    /// `/private/tmp` plus the per-user `T` directories under
    /// `/private/var/folders`. Only entries untouched for at least two days
    /// are reported, so files a running app still needs are left alone.
    func scanTempFiles() async -> [CleanableItem] {
        let fm = FileManager.default
        let cutoff = Date().addingTimeInterval(-2 * 86_400)
        var roots = ["/private/tmp"]

        if let level1 = try? fm.contentsOfDirectory(atPath: "/private/var/folders") {
            for a in level1 {
                guard let level2 = try? fm.contentsOfDirectory(atPath: "/private/var/folders/\(a)") else { continue }
                for b in level2 {
                    let tmp = "/private/var/folders/\(a)/\(b)/T"
                    if fm.fileExists(atPath: tmp) { roots.append(tmp) }
                }
            }
        }

        var results: [CleanableItem] = []
        for root in roots {
            guard let entries = try? fm.contentsOfDirectory(atPath: root) else { continue }
            for entry in entries where !entry.hasPrefix(".") {
                let full = "\(root)/\(entry)"
                guard fm.isDeletableFile(atPath: full) else { continue }
                let url = URL(fileURLWithPath: full)
                let rv = try? url.resourceValues(forKeys: [.contentModificationDateKey])
                let modified = rv?.contentModificationDate ?? Date()
                guard modified < cutoff else { continue }

                let size = sizeOnDisk(at: full)
                guard size > 0 else { continue }
                var item = CleanableItem(
                    category: .tempFiles,
                    displayName: entry,
                    path: full,
                    isSafe: true
                )
                item.sizeBytes        = size
                item.exists           = true
                item.deleteEntireItem = true
                item.lastUsedDate     = modified
                item.isSelected       = false
                results.append(item)
            }
        }
        return results.sorted { $0.sizeBytes > $1.sizeBytes }
    }

    // MARK: - 6. Orphaned launch agents

    /// `~/Library/LaunchAgents` entries whose executable no longer exists —
    /// leftovers from apps that were dragged to the Trash. macOS keeps trying
    /// to start them at every login.
    func scanOrphanedLaunchAgents() async -> [CleanableItem] {
        let fm = FileManager.default
        let dir = fm.homeDirectoryForCurrentUser.appendingPathComponent("Library/LaunchAgents").path
        guard let entries = try? fm.contentsOfDirectory(atPath: dir) else { return [] }

        let systemPrefixes = ["/usr/bin/", "/bin/", "/sbin/", "/usr/sbin/",
                              "/usr/local/bin/", "/opt/homebrew/bin/", "/System/"]
        var results: [CleanableItem] = []

        for entry in entries where entry.hasSuffix(".plist") {
            let full = "\(dir)/\(entry)"
            guard let program = launchdProgramPath(plistPath: full) else { continue }
            guard program.hasPrefix("/") else { continue }
            guard !systemPrefixes.contains(where: { program.hasPrefix($0) }) else { continue }
            guard !fm.fileExists(atPath: program) else { continue }

            let size = sizeOnDisk(at: full)
            var item = CleanableItem(
                category: .launchAgents,
                displayName: String(format: LanguageManager.localized(.dynMissingBinaryFmt),
                                     (entry as NSString).deletingPathExtension),
                path: full,
                isSafe: true
            )
            item.sizeBytes        = max(size, 1)
            item.exists           = true
            item.deleteEntireItem = true
            item.isSelected       = false
            results.append(item)
        }
        return results.sorted { $0.displayName < $1.displayName }
    }

    /// `Program`, or the first entry of `ProgramArguments`, from a launchd plist.
    func launchdProgramPath(plistPath: String) -> String? {
        guard let data = FileManager.default.contents(atPath: plistPath),
              let plist = try? PropertyListSerialization.propertyList(
                  from: data, options: [], format: nil) as? [String: Any] else { return nil }

        if let program = plist["Program"] as? String { return program }
        if let args = plist["ProgramArguments"] as? [String], let first = args.first { return first }
        return nil
    }

    // MARK: - 7. Duplicates

    /// Byte-identical files in Downloads / Documents / Desktop. The most
    /// recently modified copy of each set is always kept.
    func scanDuplicates(options: ScanOptions) async -> [CleanableItem] {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let roots = ["\(home)/Downloads", "\(home)/Documents", "\(home)/Desktop"]

        // Stage 1 — bucket candidates by exact size; a duplicate must match.
        var bySize: [Int64: [(path: String, modified: Date)]] = [:]
        for root in roots {
            collectFilesBySize(URL(fileURLWithPath: root), depth: 0, maxDepth: 5,
                               minBytes: options.duplicateMinBytes, into: &bySize)
        }

        // Stage 2 — hash only the buckets that actually collide.
        var results: [CleanableItem] = []
        for (_, files) in bySize where files.count > 1 {
            var byHash: [String: [(path: String, modified: Date)]] = [:]
            for file in files {
                guard let hash = fileHash(at: file.path) else { continue }
                byHash[hash, default: []].append(file)
            }
            for (_, group) in byHash where group.count > 1 {
                let sorted = group.sorted { $0.modified > $1.modified }
                let keeper = (sorted[0].path as NSString).lastPathComponent
                for dup in sorted.dropFirst() {
                    var item = CleanableItem(
                        category: .duplicates,
                        displayName: String(format: LanguageManager.localized(.dynCopyOfFmt),
                                             (dup.path as NSString).lastPathComponent, keeper),
                        path: dup.path,
                        isSafe: false
                    )
                    item.sizeBytes        = sizeOnDisk(at: dup.path)
                    item.exists           = true
                    item.deleteEntireItem = true
                    item.lastUsedDate     = dup.modified
                    item.isSelected       = false
                    results.append(item)
                }
            }
        }
        return results.sorted { $0.sizeBytes > $1.sizeBytes }
    }

    private func collectFilesBySize(_ dir: URL,
                                    depth: Int,
                                    maxDepth: Int,
                                    minBytes: Int64,
                                    into bucket: inout [Int64: [(path: String, modified: Date)]]) {
        guard depth <= maxDepth else { return }
        guard let entries = try? FileManager.default.contentsOfDirectory(
            at: dir,
            includingPropertiesForKeys: [.isRegularFileKey, .isDirectoryKey,
                                         .fileSizeKey, .contentModificationDateKey],
            options: [.skipsHiddenFiles]
        ) else { return }

        for entry in entries {
            guard let rv = try? entry.resourceValues(forKeys: [
                .isRegularFileKey, .isDirectoryKey, .fileSizeKey, .contentModificationDateKey
            ]) else { continue }

            if rv.isDirectory == true {
                if Self.bundleExtensions.contains(entry.pathExtension) { continue }
                if Self.crawlSkipDirectories.contains(entry.lastPathComponent) { continue }
                collectFilesBySize(entry, depth: depth + 1, maxDepth: maxDepth,
                                   minBytes: minBytes, into: &bucket)
            } else if rv.isRegularFile == true {
                let size = Int64(rv.fileSize ?? 0)
                guard size >= minBytes else { continue }
                bucket[size, default: []].append(
                    (entry.path, rv.contentModificationDate ?? .distantPast))
            }
        }
    }

    /// SHA-256 of the file, streamed in 1 MB chunks so a multi-gigabyte movie
    /// never lands in memory all at once.
    private func fileHash(at path: String) -> String? {
        guard let handle = FileHandle(forReadingAtPath: path) else { return nil }
        defer { try? handle.close() }

        var hasher = SHA256()
        while true {
            // `try?` already flattens the Data?? that read(upToCount:) returns.
            guard let data = try? handle.read(upToCount: 1_048_576), !data.isEmpty else { break }
            hasher.update(data: data)
        }
        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }

    // MARK: - 8. Large files

    /// Everything above the configured threshold across the user's own folders.
    func scanLargeFiles(options: ScanOptions) async -> [CleanableItem] {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let roots = ["\(home)/Documents", "\(home)/Desktop", "\(home)/Downloads",
                     "\(home)/Movies", "\(home)/Music"]

        var results: [CleanableItem] = []
        for root in roots {
            collectLargeFiles(URL(fileURLWithPath: root), depth: 0, maxDepth: 4,
                              minBytes: options.largeFileMinBytes, into: &results)
        }
        return results.sorted { $0.sizeBytes > $1.sizeBytes }
    }

    private func collectLargeFiles(_ dir: URL,
                                   depth: Int,
                                   maxDepth: Int,
                                   minBytes: Int64,
                                   into results: inout [CleanableItem]) {
        guard depth <= maxDepth else { return }
        guard let entries = try? FileManager.default.contentsOfDirectory(
            at: dir,
            includingPropertiesForKeys: [.isRegularFileKey, .isDirectoryKey,
                                         .totalFileAllocatedSizeKey, .contentAccessDateKey],
            options: [.skipsHiddenFiles]
        ) else { return }

        for entry in entries {
            guard let rv = try? entry.resourceValues(forKeys: [
                .isRegularFileKey, .isDirectoryKey, .totalFileAllocatedSizeKey, .contentAccessDateKey
            ]) else { continue }

            if rv.isDirectory == true {
                if Self.bundleExtensions.contains(entry.pathExtension) { continue }
                collectLargeFiles(entry, depth: depth + 1, maxDepth: maxDepth,
                                  minBytes: minBytes, into: &results)
            } else if rv.isRegularFile == true {
                let size = Int64(rv.totalFileAllocatedSize ?? 0)
                guard size >= minBytes else { continue }
                var item = CleanableItem(
                    category: .largeFiles,
                    displayName: entry.lastPathComponent,
                    path: entry.path,
                    isSafe: false
                )
                item.sizeBytes        = size
                item.exists           = true
                item.deleteEntireItem = true
                item.lastUsedDate     = rv.contentAccessDate
                item.isSelected       = false
                results.append(item)
            }
        }
    }

    // MARK: - 9. Build output

    /// A build folder and the manifest that must sit beside it. Requiring the
    /// manifest keeps an unrelated `bin` or `target` folder from being taken
    /// for build output.
    private struct BuildOutputRule {
        let folder: String
        let toolchain: String
        let isManifest: (String) -> Bool
    }

    private static let buildOutputRules: [BuildOutputRule] = {
        let dotnet: (String) -> Bool = {
            $0.hasSuffix(".csproj") || $0.hasSuffix(".fsproj") || $0.hasSuffix(".vbproj")
        }
        let gradle: (String) -> Bool = { $0.hasPrefix("build.gradle") || $0.hasPrefix("settings.gradle") }
        return [
            BuildOutputRule(folder: "target", toolchain: "Rust", isManifest: { $0 == "Cargo.toml" }),
            BuildOutputRule(folder: "bin", toolchain: ".NET", isManifest: dotnet),
            BuildOutputRule(folder: "obj", toolchain: ".NET", isManifest: dotnet),
            BuildOutputRule(folder: ".build", toolchain: "Swift", isManifest: { $0 == "Package.swift" }),
            BuildOutputRule(folder: "Pods", toolchain: "CocoaPods", isManifest: { $0 == "Podfile" }),
            BuildOutputRule(folder: ".next", toolchain: "Next.js", isManifest: { $0.hasPrefix("next.config.") }),
            BuildOutputRule(folder: "build", toolchain: "Gradle", isManifest: gradle),
            BuildOutputRule(folder: ".gradle", toolchain: "Gradle", isManifest: gradle),
        ]
    }()

    /// Folders never worth descending into while looking for build output.
    private static let buildCrawlSkip: Set<String> = [
        "node_modules", "vendor", "Pods", "DerivedData", "__pycache__", "venv",
        "target", "bin", "obj", "build", "dist",
    ]

    /// What a project's build writes next to its sources: Rust `target`,
    /// .NET `bin`/`obj`, SwiftPM `.build`, CocoaPods, Next.js, Gradle. It is
    /// rebuilt by the next build, but that can take a while, so nothing is
    /// preselected.
    func scanBuildArtifacts() async -> [CleanableItem] {
        var results: [CleanableItem] = []
        var visited = Set<String>()
        for root in developerSearchRoots() {
            collectBuildOutput(in: URL(fileURLWithPath: root), root: root, depth: 0, maxDepth: 7,
                               visited: &visited, into: &results)
        }
        return results.sorted { $0.sizeBytes > $1.sizeBytes }
    }

    private func collectBuildOutput(in dir: URL,
                                    root: String,
                                    depth: Int,
                                    maxDepth: Int,
                                    visited: inout Set<String>,
                                    into results: inout [CleanableItem]) {
        guard depth <= maxDepth,
              let names = try? FileManager.default.contentsOfDirectory(atPath: dir.path) else { return }

        for name in names {
            let url = dir.appendingPathComponent(name)
            guard let values = try? url.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey]),
                  values.isDirectory == true, values.isSymbolicLink != true else { continue }

            if let rule = Self.buildOutputRules.first(where: { rule in
                rule.folder == name && names.contains(where: rule.isManifest)
            }) {
                guard visited.insert(url.path).inserted else { continue }
                let size = sizeOnDisk(at: url.path)
                guard size >= 50_000_000 else { continue }

                var item = CleanableItem(
                    category: .buildArtifacts,
                    displayName: String(format: LanguageManager.localized(.dynBuildOutputFmt),
                                        projectName(dir, root: root), "\(rule.toolchain) (\(name))"),
                    path: url.path,
                    isSafe: false
                )
                item.sizeBytes        = size
                item.exists           = true
                item.deleteEntireItem = true
                item.lastUsedDate     = (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?
                    .contentModificationDate
                item.isSelected       = false
                results.append(item)
                continue
            }

            if name.hasPrefix(".") || Self.buildCrawlSkip.contains(name) { continue }
            if Self.bundleExtensions.contains(url.pathExtension) { continue }
            collectBuildOutput(in: url, root: root, depth: depth + 1, maxDepth: maxDepth,
                               visited: &visited, into: &results)
        }
    }

    /// "Repository › project": folders such as `src-tauri` or `ios` say
    /// nothing on their own, the repository they belong to does.
    private func projectName(_ dir: URL, root: String) -> String {
        let relative = dir.path.dropFirst(root.count).split(separator: "/")
        guard let repository = relative.first else { return dir.lastPathComponent }
        let project = dir.lastPathComponent
        return repository == project ? project : "\(repository) › \(project)"
    }

    // MARK: - 10. Code-signing clones

    /// Copies of an application that macOS makes in
    /// `/var/folders/…/X/<bundle id>.code_sign_clone`, so the signature of a
    /// running app stays valid while its updater replaces the bundle. Chrome
    /// and Edge leave one behind at almost every update — dozens of 1.5 GB
    /// copies are common, and they are what made `/var/folders` look huge.
    /// The newest clone of each app is kept: the running app may be using it.
    func scanCodeSignClones() async -> [CleanableItem] {
        guard let userDir = darwinUserDirectory() else { return [] }
        let root = (userDir as NSString).appendingPathComponent("X")
        let fm = FileManager.default
        guard let owners = try? fm.contentsOfDirectory(atPath: root) else { return [] }

        let suffix = ".code_sign_clone"
        var results: [CleanableItem] = []
        for owner in owners where owner.hasSuffix(suffix) {
            let ownerPath = "\(root)/\(owner)"
            guard let clones = try? fm.contentsOfDirectory(atPath: ownerPath) else { continue }

            let stale = clones
                .map { name -> (path: String, created: Date) in
                    let path = "\(ownerPath)/\(name)"
                    let created = (try? URL(fileURLWithPath: path)
                        .resourceValues(forKeys: [.creationDateKey]))?.creationDate
                    return (path, created ?? .distantPast)
                }
                .sorted { $0.created > $1.created }
                .dropFirst()
                .map(\.path)
            guard let first = stale.first else { continue }

            // Measured together: stale clones of the same version share every
            // block, and the kept clone or the installed app usually still
            // holds them, so their sizes must not be added up.
            let bytes = ReclaimableSpace.of(stale)
            guard bytes > 0 else { continue }

            let appName = applicationName(bundleID: String(owner.dropLast(suffix.count)))
            var item = CleanableItem(
                category: .systemCache,
                displayName: String(format: LanguageManager.localized(.dynCodeSignFmt), appName, stale.count),
                path: first,
                isSafe: true
            )
            item.additionalPaths  = Array(stale.dropFirst())
            item.sizeBytes        = bytes
            item.exists           = true
            item.deleteEntireItem = true
            results.append(item)
        }
        return results.sorted { $0.sizeBytes > $1.sizeBytes }
    }

    /// The per-user folder under `/var/folders` that holds `0`, `C`, `T` and
    /// `X` (`DARWIN_USER_DIR` is its `0` subfolder).
    func darwinUserDirectory() -> String? {
        let length = confstr(_CS_DARWIN_USER_DIR, nil, 0)
        guard length > 0 else { return nil }
        var buffer = [CChar](repeating: 0, count: length)
        guard confstr(_CS_DARWIN_USER_DIR, &buffer, length) > 0 else { return nil }
        return (String(cString: buffer) as NSString).deletingLastPathComponent
    }

    private func applicationName(bundleID: String) -> String {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else {
            return bundleID
        }
        return url.deletingPathExtension().lastPathComponent
    }

    // MARK: - Search roots

    func applicationSearchPaths() -> [String] {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        return ["/Applications", "\(home)/Applications", "/Applications/Utilities"]
    }

    /// Where developers actually keep their checkouts.
    func developerSearchRoots() -> [String] {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let fm = FileManager.default
        let candidates = [
            "Projects", "Developer", "Development", "Code", "dev", "workspace",
            "repos", "src", "git", "Sites", "Documents/GitHub", "Documents/Projects",
            "Documents/Code", "Desktop/Projects",
        ]
        return candidates
            .map { "\(home)/\($0)" }
            .filter { fm.fileExists(atPath: $0) }
    }
}
