import Foundation
import AppKit   // NSWorkspace (app icons)

final class CleanerService {

    static let shared = CleanerService()
    private let fm = FileManager.default

    private init() {}

    // MARK: - Catalog

    /// Restituisce tutti i CleanableItem definiti per ogni categoria.
    func makeCatalog() -> [CleanableItem] {
        let home = fm.homeDirectoryForCurrentUser.path

        var items: [CleanableItem] = []

        // ── VS Code ───────────────────────────────────────────────────────────
        let vsBase = "\(home)/Library/Application Support/Code"
        items += [
            CleanableItem(category: .vsCode, displayName: "Cache HTTP",
                          path: "\(vsBase)/Cache", isSafe: true),
            CleanableItem(category: .vsCode, displayName: "CachedData (compiled JS)",
                          path: "\(vsBase)/CachedData", isSafe: true),
            CleanableItem(category: .vsCode, displayName: "Estensioni in cache",
                          path: "\(vsBase)/CachedExtensions", isSafe: true),
            CleanableItem(category: .vsCode, displayName: "Downloaded VSIX",
                          path: "\(vsBase)/CachedExtensionVSIXs", isSafe: true),
            CleanableItem(category: .vsCode, displayName: "VS Code Logs",
                          path: "\(vsBase)/logs", isSafe: true),
            CleanableItem(category: .vsCode, displayName: "Workspace Storage",
                          path: "\(vsBase)/User/workspaceStorage", isSafe: false),
            CleanableItem(category: .vsCode, displayName: "Global Backups",
                          path: "\(vsBase)/User/globalStorage/backup", isSafe: true),
            CleanableItem(category: .vsCode, displayName: "App Cache (Library/Caches)",
                          path: "\(home)/Library/Caches/com.microsoft.VSCode", isSafe: true),
            CleanableItem(category: .vsCode, displayName: "ShipIt Cache (updates)",
                          path: "\(home)/Library/Caches/com.microsoft.VSCode.ShipIt", isSafe: true),
            CleanableItem(category: .vsCode, displayName: "Cache GPU",
                          path: "\(home)/Library/Application Support/Code/GPUCache", isSafe: true),
        ]

        // ── Cursor ────────────────────────────────────────────────────────────
        let cursorBase = "\(home)/Library/Application Support/Cursor"
        items += [
            CleanableItem(category: .cursor, displayName: "Cache HTTP",
                          path: "\(cursorBase)/Cache", isSafe: true),
            CleanableItem(category: .cursor, displayName: "CachedData",
                          path: "\(cursorBase)/CachedData", isSafe: true),
            CleanableItem(category: .cursor, displayName: "Cursor Logs",
                          path: "\(cursorBase)/logs", isSafe: true),
            CleanableItem(category: .cursor, displayName: "App Cache",
                          path: "\(home)/Library/Caches/com.todesktop.230313mzl4w4u92", isSafe: true),
        ]

        // ── Xcode ─────────────────────────────────────────────────────────────
        items += [
            CleanableItem(category: .xcode, displayName: "DerivedData",
                          path: "\(home)/Library/Developer/Xcode/DerivedData", isSafe: true),
            CleanableItem(category: .xcode, displayName: "Cache Xcode (Library)",
                          path: "\(home)/Library/Caches/com.apple.dt.Xcode", isSafe: true),
            CleanableItem(category: .xcode, displayName: "iOS Device Support",
                          path: "\(home)/Library/Developer/Xcode/iOS DeviceSupport", isSafe: false),
            CleanableItem(category: .xcode, displayName: "watchOS Device Support",
                          path: "\(home)/Library/Developer/Xcode/watchOS DeviceSupport", isSafe: false),
            CleanableItem(category: .xcode, displayName: "visionOS Device Support",
                          path: "\(home)/Library/Developer/Xcode/visionOS DeviceSupport", isSafe: false),
            CleanableItem(category: .xcode, displayName: "tvOS Device Support",
                          path: "\(home)/Library/Developer/Xcode/tvOS DeviceSupport", isSafe: false),
            CleanableItem(category: .xcode, displayName: "Archives (past builds)",
                          path: "\(home)/Library/Developer/Xcode/Archives", isSafe: false),
            CleanableItem(category: .xcode, displayName: "SwiftUI Preview Cache",
                          path: "\(home)/Library/Developer/Xcode/Previews", isSafe: true),
        ]

        // ── Homebrew ──────────────────────────────────────────────────────────
        items += [
            CleanableItem(category: .homebrew, displayName: "Cache Homebrew",
                          path: "\(home)/Library/Caches/Homebrew", isSafe: true),
            CleanableItem(category: .homebrew, displayName: "Cache Homebrew Downloads",
                          path: "\(home)/Library/Caches/Homebrew/downloads", isSafe: true),
        ]

        // ── Node / npm / yarn / bun ───────────────────────────────────────────
        items += [
            CleanableItem(category: .nodeNpm, displayName: "Cache npm",
                          path: "\(home)/.npm/_cacache", isSafe: true),
            CleanableItem(category: .nodeNpm, displayName: "Cache pnpm store",
                          path: "\(home)/Library/pnpm/store", isSafe: true),
            CleanableItem(category: .nodeNpm, displayName: "Cache yarn (classic)",
                          path: "\(home)/Library/Caches/yarn", isSafe: true),
            CleanableItem(category: .nodeNpm, displayName: "Cache yarn (berry)",
                          path: "\(home)/.yarn/cache", isSafe: true),
            CleanableItem(category: .nodeNpm, displayName: "Cache bun",
                          path: "\(home)/.bun/install/cache", isSafe: true),
            CleanableItem(category: .nodeNpm, displayName: "Global node_modules",
                          path: "\(home)/.node_modules", isSafe: false),
        ]

        // ── Python / pip / conda ──────────────────────────────────────────────
        items += [
            CleanableItem(category: .python, displayName: "Cache pip",
                          path: "\(home)/Library/Caches/pip", isSafe: true),
            CleanableItem(category: .python, displayName: "Cache pip (XDG)",
                          path: "\(home)/.cache/pip", isSafe: true),
            CleanableItem(category: .python, displayName: "Cache Poetry",
                          path: "\(home)/Library/Caches/pypoetry", isSafe: true),
            CleanableItem(category: .python, displayName: "Conda packages",
                          path: "\(home)/opt/anaconda3/pkgs", isSafe: true),
            CleanableItem(category: .python, displayName: "Conda environments cache",
                          path: "\(home)/opt/miniconda3/pkgs", isSafe: true),
            CleanableItem(category: .python, displayName: "Cache Rye",
                          path: "\(home)/.rye/cache", isSafe: true),
            CleanableItem(category: .python, displayName: "Pacchetti pip --user (Library/Python)",
                          path: "\(home)/Library/Python", isSafe: false),
        ]

        // ── Simulatori Xcode ─────────────────────────────────────────────────
        items += [
            CleanableItem(category: .simulators, displayName: "Simulator Caches",
                          path: "\(home)/Library/Developer/CoreSimulator/Caches", isSafe: true),
            CleanableItem(category: .simulators, displayName: "Simulator Devices",
                          path: "\(home)/Library/Developer/CoreSimulator/Devices", isSafe: false),
            CleanableItem(category: .simulators, displayName: "Simulator Logs",
                          path: "\(home)/Library/Logs/CoreSimulator", isSafe: true),
            // Runtime simulator (ciascuno >3 GB)
            CleanableItem(category: .simulators, displayName: "iOS Simulator Runtimes",
                          path: "/Library/Developer/CoreSimulator/Volumes/iOS", isSafe: false),
            CleanableItem(category: .simulators, displayName: "watchOS Simulator Runtimes",
                          path: "/Library/Developer/CoreSimulator/Volumes/watchOS", isSafe: false),
            CleanableItem(category: .simulators, displayName: "tvOS Simulator Runtimes",
                          path: "/Library/Developer/CoreSimulator/Volumes/tvOS", isSafe: false),
        ]

        // ── Browser Cache ─────────────────────────────────────────────────────
        items += [
            CleanableItem(category: .browserCache, displayName: "Cache Safari",
                          path: "\(home)/Library/Caches/com.apple.Safari", isSafe: true),
            CleanableItem(category: .browserCache, displayName: "Cache WebKit",
                          path: "\(home)/Library/Caches/WebKit", isSafe: true),
            CleanableItem(category: .browserCache, displayName: "Cache Chrome (Default)",
                          path: "\(home)/Library/Caches/Google/Chrome/Default/Cache", isSafe: true),
            CleanableItem(category: .browserCache, displayName: "Cache Chrome",
                          path: "\(home)/Library/Caches/Google/Chrome", isSafe: true),
            CleanableItem(category: .browserCache, displayName: "Cache Firefox",
                          path: "\(home)/Library/Caches/Firefox", isSafe: true),
            CleanableItem(category: .browserCache, displayName: "Cache Brave",
                          path: "\(home)/Library/Caches/BraveSoftware", isSafe: true),
            CleanableItem(category: .browserCache, displayName: "Cache Arc",
                          path: "\(home)/Library/Caches/company.thebrowser.Browser", isSafe: true),
            CleanableItem(category: .browserCache, displayName: "Cache Microsoft Edge",
                          path: "\(home)/Library/Caches/Microsoft Edge", isSafe: true),
            CleanableItem(category: .browserCache, displayName: "Cache Opera",
                          path: "\(home)/Library/Caches/com.operasoftware.Opera", isSafe: true),
            CleanableItem(category: .browserCache, displayName: "Cache Vivaldi",
                          path: "\(home)/Library/Caches/com.vivaldi.Vivaldi", isSafe: true),
            CleanableItem(category: .browserCache, displayName: "Cache Tor Browser",
                          path: "\(home)/Library/Caches/org.torproject.torbrowser", isSafe: true),
        ]

        // ── Log di Sistema ────────────────────────────────────────────────────
        items += [
            CleanableItem(category: .systemLogs, displayName: "User App Logs",
                          path: "\(home)/Library/Logs", isSafe: true),
            CleanableItem(category: .systemLogs, displayName: "User Crash Reports",
                          path: "\(home)/Library/Logs/DiagnosticReports", isSafe: true),
            CleanableItem(category: .systemLogs, displayName: "System Crash Reports",
                          path: "/Library/Logs/DiagnosticReports", isSafe: true),
            CleanableItem(category: .systemLogs, displayName: "iOS Pairing Logs",
                          path: "\(home)/Library/Logs/iOS", isSafe: true),
            CleanableItem(category: .systemLogs, displayName: "System Logs (/var/log)",
                          path: "/var/log", isSafe: false),
            CleanableItem(category: .systemLogs, displayName: "ASL Logs (/var/log/asl)",
                          path: "/var/log/asl", isSafe: true),
        ]

        // ── Backup iOS ────────────────────────────────────────────────────────
        items += [
            CleanableItem(category: .iosBackups, displayName: "Backup iPhone/iPad (Finder)",
                          path: "\(home)/Library/Application Support/MobileSync/Backup",
                          isSafe: false),
            // Firmware iOS lasciati da iTunes/Finder (possono essere 5-8 GB ciascuno)
            CleanableItem(category: .iosBackups, displayName: "iOS Firmware Downloads (iTunes)",
                          path: "\(home)/Library/iTunes/iPhone Software Updates",
                          isSafe: true),
            CleanableItem(category: .iosBackups, displayName: "iOS Firmware (Music app)",
                          path: "\(home)/Music/iTunes/iPhone Software Updates",
                          isSafe: true),
        ]

        // ── System Cache ──────────────────────────────────────────────────────
        items += [
            CleanableItem(category: .systemCache, displayName: "User Cache (~Library/Caches)",
                          path: "\(home)/Library/Caches", isSafe: false),            CleanableItem(category: .systemCache, displayName: "HTTP Storages app (Library/HTTPStorages)",
                          path: "\(home)/Library/HTTPStorages", isSafe: true),        ]

        // ── Trash ─────────────────────────────────────────────────────────────
        items += [
            CleanableItem(category: .trash, displayName: "Trash",
                          path: "\(home)/.Trash", isSafe: true),
        ]

        // ── Docker ────────────────────────────────────────────────────────────
        items += [
            CleanableItem(category: .docker, displayName: "Docker Desktop (vm-data)",
                          path: "\(home)/Library/Containers/com.docker.docker/Data/vms",
                          isSafe: false),
            CleanableItem(category: .docker, displayName: "Docker log",
                          path: "\(home)/Library/Containers/com.docker.docker/Data/log",
                          isSafe: true),
            CleanableItem(category: .docker, displayName: "Docker temp builds",
                          path: "\(home)/Library/Containers/com.docker.docker/Data/tmp",
                          isSafe: true),
        ]

        // ── Aggiornamenti macOS ───────────────────────────────────────────────
        // Pacchetti di aggiornamento rimasti dopo l'installazione
        items += [
            CleanableItem(category: .macosUpdates, displayName: "macOS Update Packages",
                          path: "/Library/Updates", isSafe: true),
            CleanableItem(category: .macosUpdates, displayName: "Cache Software Update",
                          path: "\(home)/Library/Caches/com.apple.SoftwareUpdate", isSafe: true),
            CleanableItem(category: .macosUpdates, displayName: "Cache MAS (Mac App Store)",
                          path: "\(home)/Library/Caches/com.apple.appstore", isSafe: true),
            CleanableItem(category: .macosUpdates, displayName: "Cache storedContent",
                          path: "\(home)/Library/Caches/com.apple.storedContentManager", isSafe: true),
            CleanableItem(category: .macosUpdates, displayName: "macOS Installer (in /Applications)",
                          path: "/Applications/Install macOS Sequoia.app", isSafe: false),
            CleanableItem(category: .macosUpdates, displayName: "Installer macOS Sonoma",
                          path: "/Applications/Install macOS Sonoma.app", isSafe: false),
            CleanableItem(category: .macosUpdates, displayName: "Installer macOS Ventura",
                          path: "/Applications/Install macOS Ventura.app", isSafe: false),
        ]

        // ── Stato applicazioni e cache minori ─────────────────────────────────
        items += [
            // Stato salvato: ogni app può lasciarne anche centinaia di MB
            CleanableItem(category: .appState, displayName: "Saved Application State",
                          path: "\(home)/Library/Saved Application State", isSafe: true),
            // Thumbnail QuickLook (rigenerati automaticamente)
            CleanableItem(category: .appState, displayName: "Cache QuickLook thumbnails",
                          path: "\(home)/Library/Caches/com.apple.QuickLook.thumbnailcache", isSafe: true),
            CleanableItem(category: .appState, displayName: "QuickLook Cache (system)",
                          path: "/private/var/folders", isSafe: false),
            // Cache font (rigenerata al login)
            CleanableItem(category: .appState, displayName: "System Font Cache",
                          path: "/System/Library/Caches/com.apple.fondd", isSafe: true),
            CleanableItem(category: .appState, displayName: "User Font Cache",
                          path: "\(home)/Library/Caches/com.apple.ATS", isSafe: true),
            // Cache Mail
            CleanableItem(category: .appState, displayName: "Cache Mail app",
                          path: "\(home)/Library/Caches/com.apple.mail", isSafe: true),
            CleanableItem(category: .appState, displayName: "Downloaded Mail Attachments",
                          path: "\(home)/Library/Mail", isSafe: false),
            // Spotlight (può crescere molto su dischi grandi)
            CleanableItem(category: .appState, displayName: "User Spotlight Cache",
                          path: "\(home)/Library/Caches/com.apple.Spotlight", isSafe: true),
            // Time Machine snapshot locali (elencati, non gestibili qui senza sudo)
            CleanableItem(category: .appState, displayName: "iCloud Drive Cache",
                          path: "\(home)/Library/Caches/CloudKit", isSafe: false),
            // Aerial screensaver videos scaricati automaticamente da macOS (possono pesare 20-30 GB!)
            CleanableItem(category: .appState, displayName: "Aerial Screensaver Videos",
                          path: "\(home)/Library/Application Support/com.apple.wallpaper/aerials/videos",
                          isSafe: false),
            CleanableItem(category: .appState, displayName: "Ruby Gem Cache",
                          path: "\(home)/Library/Caches/org.rubygems.gem", isSafe: true),
            CleanableItem(category: .appState, displayName: "Cache CocoaPods",
                          path: "\(home)/Library/Caches/CocoaPods", isSafe: true),
            CleanableItem(category: .appState, displayName: "CocoaPods Repos",
                          path: "\(home)/.cocoapods/repos", isSafe: true),
            // Xcode-derived compilazioni Swift Package Manager
            CleanableItem(category: .appState, displayName: "Swift Package Manager (cache)",
                          path: "\(home)/Library/Caches/org.swift.swiftpm", isSafe: true),
            CleanableItem(category: .appState, displayName: "Swift Package Manager (repos)",
                          path: "\(home)/Library/org.swift.swiftpm/security", isSafe: false),
        ]

        // ── JetBrains / Android Studio ───────────────────────────────────────────
        items += [
            CleanableItem(category: .jetbrains, displayName: "JetBrains Caches",
                          path: "\(home)/Library/Caches/JetBrains", isSafe: true),
            CleanableItem(category: .jetbrains, displayName: "JetBrains Logs",
                          path: "\(home)/Library/Logs/JetBrains", isSafe: true),
            CleanableItem(category: .jetbrains, displayName: "Android Virtual Devices (AVD)",
                          path: "\(home)/.android/avd", isSafe: false),
            CleanableItem(category: .jetbrains, displayName: "Android SDK Cache",
                          path: "\(home)/.android/cache", isSafe: true),
            CleanableItem(category: .jetbrains, displayName: "Gradle Caches",
                          path: "\(home)/.gradle/caches", isSafe: true),
            CleanableItem(category: .jetbrains, displayName: "Gradle Wrapper Distributions",
                          path: "\(home)/.gradle/wrapper/dists", isSafe: true),
        ]

        // ── Dev Languages cache (Rust, Go, JVM, Flutter, PHP) ───────────────────
        items += [
            CleanableItem(category: .devLanguages, displayName: "Cargo Registry (Rust)",
                          path: "\(home)/.cargo/registry", isSafe: true),
            CleanableItem(category: .devLanguages, displayName: "Cargo Git Checkouts (Rust)",
                          path: "\(home)/.cargo/git", isSafe: true),
            CleanableItem(category: .devLanguages, displayName: "Go Module Cache",
                          path: "\(home)/go/pkg/mod/cache", isSafe: true),
            CleanableItem(category: .devLanguages, displayName: "Maven Local Repository",
                          path: "\(home)/.m2/repository", isSafe: true),
            CleanableItem(category: .devLanguages, displayName: "Flutter / Dart pub-cache",
                          path: "\(home)/.pub-cache", isSafe: true),
            CleanableItem(category: .devLanguages, displayName: "Composer Cache (PHP)",
                          path: "\(home)/.composer/cache", isSafe: true),
            CleanableItem(category: .devLanguages, displayName: "Cache uv (Python)",
                          path: "\(home)/Library/Caches/uv", isSafe: true),
        ]

        return items
    }

    // MARK: - Scan

    /// Calcola le dimensioni di ogni item e verifica se esiste.
    func scan(items: [CleanableItem]) async -> [CleanableItem] {
        await withTaskGroup(of: CleanableItem.self) { group in
            for item in items {
                group.addTask { [self] in
                    var updated = item
                    updated.exists = fm.fileExists(atPath: item.path)
                    if updated.exists {
                        let (size, denied) = directorySizeAndPermission(at: item.path)
                        updated.sizeBytes = size
                        updated.permissionDenied = denied
                        // Se non abbiamo accesso, deseleziona automaticamente
                        if denied { updated.isSelected = false }
                    }
                    return updated
                }
            }
            var result: [CleanableItem] = []
            for await item in group {
                result.append(item)
            }
            return result.sorted { a, b in
                guard let ia = items.firstIndex(where: { $0.id == a.id }),
                      let ib = items.firstIndex(where: { $0.id == b.id }) else { return false }
                return ia < ib
            }
        }
    }

    // MARK: - Clean

    /// Elimina i path selezionati. Non throwa: restituisce un CleanResult con
    /// i byte liberati e la lista degli item saltati per errore/permessi.
    func clean(
        items: [CleanableItem],
        progress: @escaping (CleanProgress) -> Void
    ) async -> CleanResult {
        let toClean = items.filter { $0.isSelected && $0.exists && !$0.permissionDenied }
        var freed: Int64 = 0
        var skipped: [String] = []
        var completed = 0

        for item in toClean {
            progress(CleanProgress(
                completed: completed,
                total: toClean.count,
                currentItem: item.displayName,
                bytesFreed: freed
            ))

            let sizeBefore = directorySizeAndPermission(at: item.path).0
            do {
                if item.deleteEntireItem {
                    try fm.removeItem(atPath: item.path)
                } else {
                    try deleteContents(at: item.path)
                }
                freed += sizeBefore
            } catch {
                skipped.append(item.displayName)
            }
            completed += 1
        }

        progress(CleanProgress(
            completed: completed,
            total: toClean.count,
            currentItem: "Done",
            bytesFreed: freed
        ))

        return CleanResult(bytesFreed: freed, skippedItems: skipped)
    }

    // MARK: - Disk Space

    /// Spazio totale e libero del volume principale.
    func diskSpaceInfo() -> (total: Int64, free: Int64) {
        guard let attrs = try? fm.attributesOfFileSystem(forPath: fm.homeDirectoryForCurrentUser.path) else {
            return (0, 0)
        }
        let total = (attrs[.systemSize] as? Int64) ?? 0
        let free  = (attrs[.systemFreeSize] as? Int64) ?? 0
        return (total, free)
    }

    // MARK: - Dynamic Scanners

    /// Scansiona ~/Downloads e restituisce i file (non directory) più grandi di `minBytes`.
    func scanLargeDownloads(minBytes: Int64 = 100_000_000) async -> [CleanableItem] {
        let downloadsURL = fm.homeDirectoryForCurrentUser.appendingPathComponent("Downloads")
        guard let enumerator = fm.enumerator(
            at: downloadsURL,
            includingPropertiesForKeys: [
                .totalFileAllocatedSizeKey,
                .isRegularFileKey,
                .contentAccessDateKey,
                .localizedNameKey
            ],
            options: [.skipsHiddenFiles],
            errorHandler: nil
        ) else { return [] }

        var result: [CleanableItem] = []
        for case let url as URL in enumerator {
            guard let rv = try? url.resourceValues(forKeys: [
                .isRegularFileKey, .totalFileAllocatedSizeKey, .contentAccessDateKey
            ]) else { continue }
            guard rv.isRegularFile == true else { continue }
            let size = Int64(rv.totalFileAllocatedSize ?? 0)
            guard size >= minBytes else { continue }

            let name = url.lastPathComponent
            var item = CleanableItem(
                category: .downloads,
                displayName: name,
                path: url.path,
                isSafe: false
            )
            item.sizeBytes = size
            item.exists = true
            item.deleteEntireItem = true
            item.lastUsedDate = rv.contentAccessDate
            item.isSelected = false  // deselezionato di default: decide l'utente
            result.append(item)
        }
        return result.sorted { $0.sizeBytes > $1.sizeBytes }
    }

    /// Scansiona /Applications e ~/Applications e restituisce le app non aperte da `olderThanMonths` mesi.
    func scanUnusedApps(olderThanMonths: Int = 6) async -> [CleanableItem] {
        let cutoff = Calendar.current.date(byAdding: .month, value: -olderThanMonths, to: Date()) ?? Date()

        var appURLs: [URL] = []
        let searchPaths = ["/Applications", fm.homeDirectoryForCurrentUser.appendingPathComponent("Applications").path]
        for searchPath in searchPaths {
            guard let entries = try? fm.contentsOfDirectory(atPath: searchPath) else { continue }
            for entry in entries where entry.hasSuffix(".app") {
                appURLs.append(URL(fileURLWithPath: "\(searchPath)/\(entry)"))
            }
        }

        return await withTaskGroup(of: CleanableItem?.self) { group in
            for appURL in appURLs {
                group.addTask { [self] in
                    let (lastUsed, version) = self.mdlsInfo(appURL: appURL)
                    // includi se mai usata O usata prima del cutoff
                    let isUnused = lastUsed == nil || lastUsed! < cutoff
                    guard isUnused else { return nil }

                    let appName = appURL.deletingPathExtension().lastPathComponent
                    var item = CleanableItem(
                        category: .unusedApps,
                        displayName: appName,
                        path: appURL.path,
                        isSafe: false
                    )
                    item.sizeBytes = self.directorySize(at: appURL.path)
                    item.exists = true
                    item.deleteEntireItem = true
                    item.lastUsedDate = lastUsed
                    item.appVersion = version
                    item.isSelected = false  // deselezionato di default
                    // Load app icon on the main thread (NSWorkspace requirement)
                    item.appIcon = await MainActor.run {
                        NSWorkspace.shared.icon(forFile: appURL.path)
                    }
                    return item
                }
            }
            var result: [CleanableItem] = []
            for await item in group {
                if let item { result.append(item) }
            }
            return result.sorted { ($0.lastUsedDate ?? .distantPast) < ($1.lastUsedDate ?? .distantPast) }
        }
    }

    // MARK: - Orphaned app data

    /// Scansiona Library/Application Support, Library/Caches e Library/Containers
    /// cercando cartelle il cui bundle ID non corrisponde ad alcuna app installata.
    func scanOrphanedAppData() async -> [CleanableItem] {
        let home = fm.homeDirectoryForCurrentUser.path

        // 1. Costruisci set di bundle ID installati
        let installedIDs = buildInstalledBundleIDs(home: home)

        // 2. Bundle prefix di sistema/Apple sempre da escludere
        let systemPrefixes = ["com.apple.", "com.crashlytics.", "io.fabric."]

        // 3. Bundle ID già gestiti da categorie specifiche (evita duplicati)
        let knownManagedIDs: Set<String> = [
            "com.microsoft.vscode", "code",
            "com.todesktop.230313mzl4w4u92",
            "com.docker.docker",
            "com.apple.safari",
            "com.google.chrome",
            "org.mozilla.firefox",
            "com.brave.browser",
        ]

        // 4. Directory da analizzare: (path, label)
        let scanDirs: [(String, String)] = [
            ("\(home)/Library/Application Support", "Application Support"),
            ("\(home)/Library/Caches",              "Caches"),
            ("\(home)/Library/Containers",          "Containers"),
        ]

        var orphaned: [CleanableItem] = []

        for (dirPath, dirLabel) in scanDirs {
            guard let entries = try? fm.contentsOfDirectory(atPath: dirPath) else { continue }

            for entry in entries {
                // Considera solo nomi che sembrano bundle ID (almeno un punto)
                guard entry.contains(".") else { continue }

                let entryLower = entry.lowercased()

                // Salta prefissi di sistema
                if systemPrefixes.contains(where: { entryLower.hasPrefix($0) }) { continue }

                // Salta quelli già gestiti da altre categorie
                if knownManagedIDs.contains(entryLower) { continue }

                // Salta se l'app è ancora installata
                if installedIDs.contains(entryLower) { continue }

                let fullPath = (dirPath as NSString).appendingPathComponent(entry)
                var isDir: ObjCBool = false
                fm.fileExists(atPath: fullPath, isDirectory: &isDir)
                guard isDir.boolValue else { continue }

                let (size, denied) = directorySizeAndPermission(at: fullPath)
                // Ignora cartelle troppo piccole (< 512 KB) o vuote
                guard size > 524_288 else { continue }

                var item = CleanableItem(
                    category: .orphanedData,
                    displayName: "\(entry)  (\(dirLabel))",
                    path: fullPath,
                    isSafe: false
                )
                item.sizeBytes        = size
                item.exists           = true
                item.deleteEntireItem = true
                item.permissionDenied = denied
                item.isSelected       = false   // deselezionato di default: decide l'utente
                orphaned.append(item)
            }
        }

        return orphaned.sorted { $0.sizeBytes > $1.sizeBytes }
    }

    /// Costruisce un Set di bundle ID (lowercase) di tutte le app installate.
    private func buildInstalledBundleIDs(home: String) -> Set<String> {
        var ids = Set<String>()
        let appDirs = [
            "/Applications",
            "/System/Applications",
            "/System/Applications/Utilities",
            "\(home)/Applications",
        ]
        for dir in appDirs {
            guard let entries = try? fm.contentsOfDirectory(atPath: dir) else { continue }
            for entry in entries where entry.hasSuffix(".app") {
                let appPath = (dir as NSString).appendingPathComponent(entry)
                if let bundle = Bundle(path: appPath),
                   let bundleID = bundle.bundleIdentifier {
                    ids.insert(bundleID.lowercased())
                    // Inserisci anche il nome senza estensione come fallback
                    let name = (appPath as NSString).lastPathComponent
                        .replacingOccurrences(of: ".app", with: "")
                    ids.insert(name.lowercased())
                }
            }
        }
        return ids
    }

    /// Esegue `mdls` per leggere data ultimo uso e versione di un'app.
    /// Uses both kMDItemLastUsedDate and kMDItemLastOpenedDate, taking the
    /// most recent. Falls back to checking preferences / container existence
    /// to avoid false "Never opened" for apps Spotlight hasn't indexed yet.
    private func mdlsInfo(appURL: URL) -> (lastUsed: Date?, version: String?) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/mdls")
        process.arguments = [
            "-name", "kMDItemLastUsedDate",
            "-name", "kMDItemLastOpenedDate",
            "-name", "kMDItemVersion",
            appURL.path
        ]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()
        try? process.run()
        process.waitUntilExit()

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        let output = String(data: data, encoding: .utf8) ?? ""

        var lastUsed: Date? = nil
        var lastOpened: Date? = nil
        var version: String? = nil

        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd HH:mm:ss +zzzz"
        df.locale = Locale(identifier: "en_US_POSIX")

        for line in output.components(separatedBy: "\n") {
            if line.contains("kMDItemLastUsedDate") && !line.contains("kMDItemLastOpenedDate") && !line.contains("null") {
                let parts = line.components(separatedBy: "= ")
                if parts.count >= 2 {
                    let dateStr = parts[1].trimmingCharacters(in: .whitespaces)
                    lastUsed = df.date(from: dateStr)
                }
            }
            if line.contains("kMDItemLastOpenedDate") && !line.contains("null") {
                let parts = line.components(separatedBy: "= ")
                if parts.count >= 2 {
                    let dateStr = parts[1].trimmingCharacters(in: .whitespaces)
                    lastOpened = df.date(from: dateStr)
                }
            }
            if line.contains("kMDItemVersion") && !line.contains("null") {
                let parts = line.components(separatedBy: "= ")
                if parts.count >= 2 {
                    version = parts[1]
                        .trimmingCharacters(in: .whitespaces)
                        .trimmingCharacters(in: CharacterSet(charactersIn: "\""))
                }
            }
        }

        // Take whichever date is more recent
        let mdlsDate: Date?
        switch (lastUsed, lastOpened) {
        case (let a?, let b?): mdlsDate = a > b ? a : b
        case (let a?, nil):    mdlsDate = a
        case (nil, let b?):    mdlsDate = b
        case (nil, nil):       mdlsDate = nil
        }

        // ── Fallback: if Spotlight has no date, check for signs of prior use ──
        // Many apps write a preferences plist or create a container on first launch.
        // If those exist we know the app was opened, but we don't know when
        // (so we return a sentinel far in the past rather than nil, to avoid
        //  the misleading "Never opened" label).
        if mdlsDate == nil {
            if let bundleID = Bundle(path: appURL.path)?.bundleIdentifier {
                let home = fm.homeDirectoryForCurrentUser.path
                let signals = [
                    "\(home)/Library/Preferences/\(bundleID).plist",
                    "\(home)/Library/Containers/\(bundleID)",
                    "\(home)/Library/Application Support/\(bundleID)",
                    "\(home)/Library/Group Containers/\(bundleID)",
                ]
                if signals.contains(where: { fm.fileExists(atPath: $0) }) {
                    // App was opened before, but Spotlight lost the date.
                    // Return distantPast so it still appears in the list as
                    // "opened long ago" rather than "Never opened".
                    return (Date.distantPast, version)
                }
            }
        }

        return (mdlsDate, version)
    }

    // MARK: - APFS Volumes

    /// Parses `diskutil apfs list` output and returns one APFSVolume per APFS volume found.
    func scanAPFSVolumes() async -> [APFSVolume] {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/sbin/diskutil")
        process.arguments = ["apfs", "list"]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()
        try? process.run()
        process.waitUntilExit()
        let output = String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""

        var results: [APFSVolume] = []
        var currentDisk: String? = nil
        var currentRole: APFSVolume.Role? = nil

        for line in output.components(separatedBy: "\n") {
            // Match volume line: "APFS Volume Disk (Role):   disk3s1 (Data)"
            if line.contains("APFS Volume Disk") {
                // Extract disk id and role from e.g. "disk3s5 (System)"
                let parts = line.components(separatedBy: ":")
                guard parts.count >= 2 else { continue }
                let right = parts[parts.count - 1].trimmingCharacters(in: .whitespaces)
                // right = "disk3s5 (System)"
                let tokens = right.components(separatedBy: " ")
                currentDisk = tokens.first
                // Role is inside parentheses, or "No specific role"
                if right.contains("No specific role") {
                    currentRole = .unknown
                } else if let open = right.firstIndex(of: "("),
                          let close = right.firstIndex(of: ")") {
                    let roleName = String(right[right.index(after: open)..<close])
                    currentRole = APFSVolume.Role(rawValue: roleName) ?? .unknown
                } else {
                    currentRole = .unknown
                }
                continue
            }

            // Match capacity line: "Capacity Consumed:         226172026880 B (226.2 GB)"
            if line.contains("Capacity Consumed"), let disk = currentDisk, let role = currentRole {
                let parts = line.components(separatedBy: ":")
                guard parts.count >= 2 else { continue }
                let right = parts[parts.count - 1].trimmingCharacters(in: .whitespaces)
                // right = "226172026880 B (226.2 GB)"
                let bytesStr = right.components(separatedBy: " ").first ?? "0"
                let bytes = Int64(bytesStr) ?? 0
                results.append(APFSVolume(diskID: disk, role: role, bytes: bytes))
                currentDisk = nil
                currentRole = nil
                continue
            }
        }

        return results.sorted { $0.bytes > $1.bytes }
    }

    // MARK: - Git temporary pack files

    /// Cerca file `tmp_pack_*` orfani nelle cartelle `.git/objects/pack` delle repository Git
    /// trovate nelle directory di sviluppo più comuni (profondità massima 4).
    /// Questi file vengono creati da `git gc` o `git fetch` interrotti e non vengono
    /// mai referenziati come oggetti validi: sono sempre sicuri da eliminare.
    func scanGitTmpPacks() async -> [CleanableItem] {
        let home = fm.homeDirectoryForCurrentUser
        var result: [CleanableItem] = []
        var visitedPackDirs = Set<String>()

        let candidateRoots: [URL] = [
            home,
            home.appendingPathComponent("Documents"),
            home.appendingPathComponent("Desktop"),
            home.appendingPathComponent("Developer"),
            home.appendingPathComponent("Projects"),
            home.appendingPathComponent("Code"),
            home.appendingPathComponent("GitHub"),
            home.appendingPathComponent("repos"),
            home.appendingPathComponent("workspace"),
        ].filter { fm.fileExists(atPath: $0.path) }

        for root in candidateRoots {
            collectGitTmpPacks(in: root, depth: 0, maxDepth: 4,
                               visited: &visitedPackDirs, result: &result)
        }
        return result.sorted { $0.sizeBytes > $1.sizeBytes }
    }

    /// Ricerca ricorsiva con profondità limitata: per ogni directory che contiene
    /// una cartella `.git/objects/pack`, enumera i file `tmp_pack_*`.
    private func collectGitTmpPacks(in directory: URL,
                                    depth: Int,
                                    maxDepth: Int,
                                    visited: inout Set<String>,
                                    result: inout [CleanableItem]) {
        // Controlla se questa directory è una repo git
        let packDir = directory
            .appendingPathComponent(".git")
            .appendingPathComponent("objects")
            .appendingPathComponent("pack")

        if fm.fileExists(atPath: packDir.path) && !visited.contains(packDir.path) {
            visited.insert(packDir.path)
            let repoName = directory.lastPathComponent
            if let contents = try? fm.contentsOfDirectory(
                at: packDir,
                includingPropertiesForKeys: [.totalFileAllocatedSizeKey],
                options: []
            ) {
                for fileURL in contents where fileURL.lastPathComponent.hasPrefix("tmp_pack_") {
                    let size = Int64(
                        (try? fileURL.resourceValues(forKeys: [.totalFileAllocatedSizeKey]))?
                            .totalFileAllocatedSize ?? 0
                    )
                    var item = CleanableItem(
                        category: .gitTmpPack,
                        displayName: "\(fileURL.lastPathComponent)  (\(repoName)/.git)",
                        path: fileURL.path,
                        isSafe: true
                    )
                    item.sizeBytes = size
                    item.exists = true
                    item.deleteEntireItem = true
                    result.append(item)
                }
            }
        }

        guard depth < maxDepth else { return }

        let skipDirs: Set<String> = [
            "node_modules", "vendor", "target", "build", "dist", ".build",
            "Pods", ".gradle", ".cargo", "DerivedData", "__pycache__",
        ]

        guard let contents = try? fm.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        ) else { return }

        for item in contents {
            let name = item.lastPathComponent
            guard !skipDirs.contains(name) else { continue }
            var isDir: ObjCBool = false
            guard fm.fileExists(atPath: item.path, isDirectory: &isDir), isDir.boolValue else { continue }
            collectGitTmpPacks(in: item, depth: depth + 1, maxDepth: maxDepth,
                               visited: &visited, result: &result)
        }
    }

    // MARK: - Private helpers

    /// Restituisce (dimensione, rootDenied).
    /// rootDenied = true SOLO se il path radice stesso non è leggibile.
    /// Sottocartelle inaccessibili vengono saltate senza marcare denied.
    private func directorySizeAndPermission(at path: String) -> (Int64, Bool) {
        // Radice non leggibile → denied immediato
        guard fm.isReadableFile(atPath: path) else {
            return (0, true)
        }

        var size: Int64 = 0
        guard let enumerator = fm.enumerator(
            at: URL(fileURLWithPath: path),
            includingPropertiesForKeys: [.totalFileAllocatedSizeKey, .fileAllocatedSizeKey],
            options: [.skipsHiddenFiles],
            errorHandler: { _, _ in
                return false   // salta la sottocartella senza marcare denied
            }
        ) else {
            return (0, true)
        }

        for case let fileURL as URL in enumerator {
            guard let rv = try? fileURL.resourceValues(
                forKeys: [.totalFileAllocatedSizeKey, .fileAllocatedSizeKey]
            ) else { continue }
            size += Int64(rv.totalFileAllocatedSize ?? rv.fileAllocatedSize ?? 0)
        }
        // denied è false: il root è accessibile (le sottocartelle protette sono solo parziali)
        return (size, false)
    }

    // Wrapper retrocompatibile usato da scanLargeDownloads
    private func directorySize(at path: String) -> Int64 {
        directorySizeAndPermission(at: path).0
    }

    /// Elimina il contenuto della directory senza rimuovere la directory stessa.
    /// Prosegue anche se alcuni figli non sono eliminabili (permessi),
    /// restituisce la lista dei nomi saltati.
    @discardableResult
    private func deleteContents(at path: String) throws -> [String] {
        var isDirectory: ObjCBool = false
        guard fm.fileExists(atPath: path, isDirectory: &isDirectory) else { return [] }

        if isDirectory.boolValue {
            let contents = try fm.contentsOfDirectory(atPath: path)
            var skipped: [String] = []
            for name in contents {
                let child = (path as NSString).appendingPathComponent(name)
                do {
                    try fm.removeItem(atPath: child)
                } catch {
                    skipped.append(name)
                }
            }
            return skipped
        } else {
            try fm.removeItem(atPath: path)
            return []
        }
    }
}
