import Foundation
import AppKit   // NSWorkspace (app icons)

final class CleanerService {

    static let shared = CleanerService()
    let fm = FileManager.default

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
                          path: "\(home)/Library/Caches", isSafe: false),
            CleanableItem(category: .systemCache, displayName: "HTTP Storages app (Library/HTTPStorages)",
                          path: "\(home)/Library/HTTPStorages", isSafe: true),
        ]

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
            // Non /private/var/folders: lì vivono le cartelle temporanee e le
            // cache di *ogni* utente e servizio di sistema, con socket e
            // database in uso. Ciò che vi si può pulire davvero lo trovano
            // scanTempFiles e scanCodeSignClones.
            // Cache font (rigenerata al login)
            CleanableItem(category: .appState, displayName: "System Font Cache",
                          path: "/System/Library/Caches/com.apple.fondd", isSafe: true),
            CleanableItem(category: .appState, displayName: "User Font Cache",
                          path: "\(home)/Library/Caches/com.apple.ATS", isSafe: true),
            // Cache Mail
            CleanableItem(category: .appState, displayName: "Cache Mail app",
                          path: "\(home)/Library/Caches/com.apple.mail", isSafe: true),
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
            CleanableItem(category: .devLanguages, displayName: "NuGet packages (.NET)",
                          path: "\(home)/.nuget/packages", isSafe: true),
            CleanableItem(category: .devLanguages, displayName: "Flutter / Dart pub-cache",
                          path: "\(home)/.pub-cache", isSafe: true),
            CleanableItem(category: .devLanguages, displayName: "Composer Cache (PHP)",
                          path: "\(home)/.composer/cache", isSafe: true),
            CleanableItem(category: .devLanguages, displayName: "Cache uv (Python)",
                          path: "\(home)/Library/Caches/uv", isSafe: true),
        ]

        // Preselezionati solo gli item sicuri: backup iOS, macchine virtuali
        // Docker o simulatori non devono finire nella pulizia senza una
        // scelta esplicita dell'utente.
        return items.map { item in
            var item = item
            item.isSelected = item.isSafe
            return item
        }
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
            let order = Dictionary(uniqueKeysWithValues: items.enumerated().map { ($1.id, $0) })
            return result.sorted { (order[$0.id] ?? 0) < (order[$1.id] ?? 0) }
        }
    }

    // MARK: - Clean

    /// Cosa fare, come amministratore, di un path rifiutato per permessi.
    enum PrivilegedAction: String {
        /// Spostarlo nel Cestino, come fa il Finder.
        case moveToTrash
        /// Eliminarlo del tutto (app, file singoli, contenuto del Cestino).
        case removeTree
        /// Eliminare i file lasciando la struttura delle cartelle: i servizi
        /// che scrivono in /var/log o /Library/Logs si aspettano di trovarla.
        case removeFiles
    }

    struct PrivilegedRemoval {
        let path: String
        let action: PrivilegedAction
    }

    /// Un item durante la pulizia, fino alla misura finale.
    private struct CleanAttempt {
        let item: CleanableItem
        /// `item.path` più gli `additionalPaths` ancora presenti.
        let paths: [String]
        let bytesBefore: Int64
        let toTrash: Bool
        var errors: [(reason: String, isPermission: Bool)] = []
        var denied: [PrivilegedRemoval] = []

        var hadProblems: Bool { !errors.isEmpty || !denied.isEmpty }
    }

    /// Elimina i path selezionati. Non throwa: restituisce un CleanResult con
    /// lo spazio realmente liberato (misurato dopo l'eliminazione, non stimato
    /// dalla scansione), quello spostato nel Cestino e gli item non puliti.
    ///
    /// Ogni path passa da `SafetyGuard` prima di essere toccato. Con
    /// l'impostazione "sposta nel Cestino" gli elementi vengono spostati invece
    /// che rimossi, tranne quelli che sono già nel Cestino: spostarli lì non
    /// libererebbe nulla, quindi vengono eliminati definitivamente. Ciò che
    /// l'utente non può rimuovere da solo viene ritentato alla fine con una
    /// sola richiesta della password di amministratore. Il risultato di ogni
    /// item finisce nel registro eliminazioni.
    func clean(
        items: [CleanableItem],
        progress: @escaping (CleanProgress) -> Void
    ) async -> CleanResult {
        let safety = SafetyGuard.shared
        let selected = items.filter { $0.isSelected && $0.exists && !$0.permissionDenied }
        // Il Cestino si svuota per primo, così ciò che questa stessa pulizia vi
        // sposta resta recuperabile.
        let toClean = selected.filter { safety.isInTrash($0.path) }
            + selected.filter { !safety.isInTrash($0.path) }
        let useTrash = UserDefaults.standard.bool(forKey: AppSettings.Key.moveToTrash)

        var result = CleanResult()
        var log: [DeletionRecord] = []
        var pending: [CleanAttempt] = []

        func report(_ completed: Int, _ name: String) {
            progress(CleanProgress(completed: completed, total: toClean.count, currentItem: name,
                                   bytesFreed: result.bytesFreed + result.bytesMovedToTrash))
        }

        for (index, item) in toClean.enumerated() {
            report(index, item.displayName)

            let emptying = !item.deleteEntireItem
            if let reason = safety.blockReason(for: item.path, emptyingOnly: emptying) {
                result.failures.append(CleanFailure(name: item.displayName, reason: reason,
                                                    isPermission: false, bytesLeft: item.sizeBytes))
                continue
            }
            // Già sparito, ad esempio perché stava in una cartella pulita prima.
            guard itemExists(item.path) else { continue }

            let toTrash = useTrash && !safety.isInTrash(item.path)
            let extras = item.additionalPaths.filter {
                safety.blockReason(for: $0) == nil && itemExists($0)
            }
            let paths = [item.path] + extras
            var attempt = CleanAttempt(item: item, paths: paths,
                                       bytesBefore: ReclaimableSpace.of(paths),
                                       toTrash: toTrash)
            if emptying {
                emptyContents(of: item.path, into: &attempt)
                for extra in extras { removeEntirely(extra, into: &attempt) }
            } else {
                for path in paths { removeEntirely(path, into: &attempt) }
            }

            if attempt.denied.isEmpty {
                finish(attempt, into: &result, log: &log)
            } else {
                pending.append(attempt)
            }
        }

        // ── Secondo tentativo con privilegi di amministratore ────────────
        if !pending.isEmpty {
            report(toClean.count, "Authorization…")
            let authorized = runPrivileged(pending.flatMap(\.denied))
            for var attempt in pending {
                let left = attempt.denied.filter {
                    // removeFiles lascia le cartelle per scelta: conta solo
                    // se dentro sono rimasti dei file.
                    $0.action == .removeFiles ? sizeOnDisk(at: $0.path) > 0 : itemExists($0.path)
                }
                if !authorized || !left.isEmpty {
                    attempt.errors.append((authorized ? "permission denied" : "authorization cancelled", true))
                }
                finish(attempt, into: &result, log: &log)
            }
        }

        DeletionLogService.shared.append(log)
        report(toClean.count, "Done")
        return result
    }

    /// Misura ciò che resta e registra l'esito di un item.
    private func finish(_ attempt: CleanAttempt, into result: inout CleanResult, log: inout [DeletionRecord]) {
        // Senza errori non resta nulla da misurare: si evita di ripercorrere
        // cartelle che possono contenere centinaia di migliaia di file.
        let bytesLeft = attempt.hadProblems ? ReclaimableSpace.of(attempt.paths) : 0
        let removed = max(0, attempt.bytesBefore - bytesLeft)
        if attempt.toTrash {
            result.bytesMovedToTrash += removed
        } else {
            result.bytesFreed += removed
        }

        let succeeded = attempt.errors.isEmpty
        if let first = attempt.errors.first {
            result.failures.append(CleanFailure(
                name: attempt.item.displayName,
                reason: first.reason,
                isPermission: attempt.errors.contains(where: \.isPermission),
                bytesLeft: bytesLeft))
        }
        log.append(DeletionRecord(date: Date(), path: attempt.item.path,
                                  displayName: attempt.item.displayName,
                                  source: attempt.item.category.rawValue,
                                  bytes: removed, movedToTrash: attempt.toTrash,
                                  succeeded: succeeded))
    }

    /// Rimuove `path` per intero (app, file, cartella orfana).
    private func removeEntirely(_ path: String, into attempt: inout CleanAttempt) {
        do {
            try remove(path: path, useTrash: attempt.toTrash)
        } catch where isNotFoundError(error) {
            // Sparito nel frattempo: è il risultato voluto.
        } catch {
            if SafetyGuard.isSystemProtected(path) {
                attempt.errors.append(("protected by System Integrity Protection", false))
            } else if isPermissionError(error) {
                attempt.denied.append(PrivilegedRemoval(
                    path: path, action: attempt.toTrash ? .moveToTrash : .removeTree))
            } else {
                attempt.errors.append((error.localizedDescription, false))
            }
        }
    }

    /// Svuota una cartella lasciandola al suo posto. Prosegue anche se alcuni
    /// figli non sono eliminabili: quelli rifiutati per permessi vengono
    /// raccolti per il tentativo come amministratore.
    private func emptyContents(of path: String, into attempt: inout CleanAttempt) {
        var isDirectory: ObjCBool = false
        guard fm.fileExists(atPath: path, isDirectory: &isDirectory) else { return }
        guard isDirectory.boolValue else {
            removeEntirely(path, into: &attempt)
            return
        }

        let children: [String]
        do {
            children = try fm.contentsOfDirectory(atPath: path)
        } catch {
            // La cartella stessa non è elencabile: di solito è la privacy di
            // macOS (Accesso completo al disco), che nemmeno root supera.
            attempt.errors.append((error.localizedDescription, isPermissionError(error)))
            return
        }

        let inTrash = SafetyGuard.shared.isInTrash(path)
        for name in children {
            let child = (path as NSString).appendingPathComponent(name)
            do {
                try remove(path: child, useTrash: attempt.toTrash)
            } catch where isNotFoundError(error) {
                continue
            } catch where SafetyGuard.isSystemProtected(child) {
                // Contenuto di sistema protetto da SIP: resta dov'è per
                // scelta di macOS, non è un errore da segnalare.
                continue
            } catch {
                if isPermissionError(error) {
                    let action: PrivilegedAction = attempt.toTrash ? .moveToTrash
                        : inTrash ? .removeTree : .removeFiles
                    attempt.denied.append(PrivilegedRemoval(path: child, action: action))
                } else {
                    attempt.errors.append((error.localizedDescription, false))
                }
            }
        }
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
                    let (lastUsed, version) = self.appInfo(appURL: appURL)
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
    /// Version string and best-effort "last used" date for an app bundle.
    func appInfo(appURL: URL) -> (lastUsed: Date?, version: String?) {
        let bundleID = bundleIdentifier(appURL: appURL)
        return (lastUsedDate(appURL: appURL, bundleID: bundleID),
                bundleVersion(appURL: appURL))
    }

    /// `CFBundleIdentifier` straight from the bundle's Info.plist.
    func bundleIdentifier(appURL: URL) -> String? {
        infoPlist(appURL: appURL)?["CFBundleIdentifier"] as? String
    }

    private func bundleVersion(appURL: URL) -> String? {
        guard let plist = infoPlist(appURL: appURL) else { return nil }
        return (plist["CFBundleShortVersionString"] as? String)
            ?? (plist["CFBundleVersion"] as? String)
    }

    private func infoPlist(appURL: URL) -> [String: Any]? {
        let path = appURL.appendingPathComponent("Contents/Info.plist").path
        guard let data = fm.contents(atPath: path) else { return nil }
        return try? PropertyListSerialization.propertyList(
            from: data, options: [], format: nil) as? [String: Any]
    }

    /// When the app was last used, or `nil` if nothing suggests it ever ran.
    ///
    /// Spotlight's `kMDItemLastUsedDate` is the authoritative source, but it is
    /// `(null)` whenever the volume index is read-only or the bundle was never
    /// indexed — on some machines that is *every* application, and the previous
    /// implementation then reported the whole /Applications folder as unused.
    /// So the Spotlight answer is combined with the traces an app leaves on
    /// disk when it runs, and the most recent of them wins.
    func lastUsedDate(appURL: URL, bundleID: String?) -> Date? {
        var candidates: [Date] = []

        if let spotlight = spotlightLastUsed(appURL: appURL) {
            candidates.append(spotlight)
        }
        // Launching an app reads its executable, so the access time moves even
        // when nothing else does.
        if let executable = infoPlist(appURL: appURL)?["CFBundleExecutable"] as? String {
            let exe = appURL.appendingPathComponent("Contents/MacOS/\(executable)")
            if let rv = try? exe.resourceValues(forKeys: [.contentAccessDateKey]),
               let accessed = rv.contentAccessDate {
                candidates.append(accessed)
            }
        }
        // Support files the app rewrites while it is in use.
        for path in usageTracePaths(appURL: appURL, bundleID: bundleID) {
            guard let attributes = try? fm.attributesOfItem(atPath: path),
                  let modified = attributes[.modificationDate] as? Date else { continue }
            candidates.append(modified)
        }

        // Anything in the future is a clock or restore artefact, not a launch.
        let now = Date()
        return candidates.filter { $0 <= now }.max()
    }

    /// Per-app files whose modification date tracks actual use.
    private func usageTracePaths(appURL: URL, bundleID: String?) -> [String] {
        let home = fm.homeDirectoryForCurrentUser.path
        let name = appURL.deletingPathExtension().lastPathComponent
        var paths: [String] = []

        if let id = bundleID {
            paths += [
                "\(home)/Library/Preferences/\(id).plist",
                "\(home)/Library/Saved Application State/\(id).savedState",
                "\(home)/Library/Containers/\(id)/Data",
                "\(home)/Library/Containers/\(id)",
                "\(home)/Library/Application Support/\(id)",
                "\(home)/Library/Caches/\(id)",
                "\(home)/Library/HTTPStorages/\(id)",
                "\(home)/Library/WebKit/\(id)",
            ]
        }
        paths.append("\(home)/Library/Application Support/\(name)")
        return paths.filter { fm.fileExists(atPath: $0) }
    }

    /// `kMDItemLastUsedDate` / `kMDItemLastOpenedDate`, when Spotlight has them.
    private func spotlightLastUsed(appURL: URL) -> Date? {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/mdls")
        process.arguments = [
            "-name", "kMDItemLastUsedDate",
            "-name", "kMDItemLastOpenedDate",
            appURL.path
        ]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()
        guard (try? process.run()) != nil else { return nil }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()

        let output = String(data: data, encoding: .utf8) ?? ""

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss Z"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)

        var dates: [Date] = []
        for line in output.components(separatedBy: "\n") where !line.contains("(null)") {
            guard let separator = line.range(of: "= ") else { continue }
            let value = line[separator.upperBound...].trimmingCharacters(in: .whitespaces)
            if let date = formatter.date(from: value) { dates.append(date) }
        }
        return dates.max()
    }

    // MARK: - APFS Volumes

    /// Volumes of the APFS container that holds the startup disk (System,
    /// Data, Preboot, Recovery, VM), from `diskutil apfs list`. Other
    /// containers — simulator runtimes, external disks — are disk images or
    /// other disks: counting them mixed up space that is not used here.
    func scanAPFSVolumes() async -> [APFSVolume] {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/sbin/diskutil")
        process.arguments = ["apfs", "list"]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()
        try? process.run()
        let output = String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        process.waitUntilExit()

        var containers: [[APFSVolume]] = []
        var startupContainer: Int? = nil
        var currentDisk: String? = nil
        var currentRole: APFSVolume.Role? = nil

        for line in output.components(separatedBy: "\n") {
            if line.contains("+-- Container ") {
                containers.append([])
                continue
            }
            // "APFS Volume Disk (Role):   disk3s1 (Data)"
            if line.contains("APFS Volume Disk") {
                let right = line.components(separatedBy: ":").last?
                    .trimmingCharacters(in: .whitespaces) ?? ""
                currentDisk = right.components(separatedBy: " ").first
                if let open = right.firstIndex(of: "("), let close = right.firstIndex(of: ")") {
                    let roleName = String(right[right.index(after: open)..<close])
                    currentRole = APFSVolume.Role(rawValue: roleName) ?? .unknown
                } else {
                    currentRole = .unknown
                }
                continue
            }
            // The container whose Data volume is mounted where macOS expects it.
            if line.contains("Mount Point:"), !line.contains("Snapshot"),
               line.components(separatedBy: "Mount Point:").last?
                   .trimmingCharacters(in: .whitespaces) == DataVolume.mountPoint {
                startupContainer = containers.count - 1
                continue
            }
            // "Capacity Consumed:         226172026880 B (226.2 GB)"
            if line.contains("Capacity Consumed"), let disk = currentDisk, let role = currentRole,
               !containers.isEmpty {
                let right = line.components(separatedBy: ":").last?
                    .trimmingCharacters(in: .whitespaces) ?? ""
                let bytes = Int64(right.components(separatedBy: " ").first ?? "") ?? 0
                containers[containers.count - 1].append(APFSVolume(diskID: disk, role: role, bytes: bytes))
                currentDisk = nil
                currentRole = nil
            }
        }

        let volumes = startupContainer.map { containers[$0] } ?? containers.first ?? []
        return volumes.sorted { $0.bytes > $1.bytes }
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

        // Spazio realmente recuperabile: i cloni APFS non si contano una
        // volta per copia (vedi ReclaimableSpace). I file nascosti si
        // contano, perché la pulizia elimina anche quelli; le sottocartelle
        // illeggibili si saltano senza marcare denied.
        return (ReclaimableSpace.of([path]), false)
    }

    // Wrapper retrocompatibile usato da scanLargeDownloads
    private func directorySize(at path: String) -> Int64 {
        directorySizeAndPermission(at: path).0
    }

    /// True quando l'errore è un rifiuto di permessi, non un problema reale.
    func isPermissionError(_ error: Error) -> Bool {
        let nsError = error as NSError
        if nsError.domain == NSCocoaErrorDomain {
            switch nsError.code {
            case NSFileWriteNoPermissionError, NSFileReadNoPermissionError,
                 NSFileWriteVolumeReadOnlyError:
                return true
            default: break
            }
        }
        if nsError.domain == NSPOSIXErrorDomain {
            return nsError.code == Int(EACCES) || nsError.code == Int(EPERM)
        }
        if let underlying = nsError.userInfo[NSUnderlyingErrorKey] as? NSError {
            return isPermissionError(underlying)
        }
        return false
    }

    /// True quando il path non esiste più (rimosso nel frattempo da altri).
    func isNotFoundError(_ error: Error) -> Bool {
        let nsError = error as NSError
        if nsError.domain == NSCocoaErrorDomain {
            return nsError.code == NSFileNoSuchFileError
        }
        return nsError.domain == NSPOSIXErrorDomain && nsError.code == Int(ENOENT)
    }

    /// Sposta nel Cestino path che l'utente non può rimuovere da solo.
    ///
    /// Più di metà delle app in /Applications appartiene a `root` (tutte quelle
    /// installate dal Mac App Store): il loro contenuto non è scrivibile
    /// dall'utente, quindi né `removeItem` né `trashItem` funzionano. Finder in
    /// quel caso chiede la password di amministratore, e questo fa lo stesso —
    /// una sola richiesta per l'intero gruppo, annullabile.
    ///
    /// - Returns: i path effettivamente spostati.
    func authenticatedMoveToTrash(paths: [String]) -> Set<String> {
        let existing = paths.filter(itemExists)
        runPrivileged(existing.map { PrivilegedRemoval(path: $0, action: .moveToTrash) })
        return Set(existing.filter { !itemExists($0) })
    }

    /// Esegue come amministratore, con una sola richiesta di password, le
    /// rimozioni che l'utente non può fare da solo.
    ///
    /// - Returns: `false` se la richiesta è stata annullata o non è partita.
    @discardableResult
    func runPrivileged(_ removals: [PrivilegedRemoval]) -> Bool {
        // Un path con un a capo romperebbe il file di elenco. Il guard viene
        // ripetuto qui: è l'ultimo controllo prima di un comando privilegiato.
        let valid = removals.filter {
            !$0.path.contains("\n")
                && itemExists($0.path)
                && SafetyGuard.shared.blockReason(for: $0.path,
                                                  emptyingOnly: $0.action == .removeFiles) == nil
        }
        guard !valid.isEmpty else { return true }

        var lists: [URL] = []
        defer { lists.forEach { try? fm.removeItem(at: $0) } }
        guard let command = privilegedCommand(
            for: valid, listDirectory: URL(fileURLWithPath: NSTemporaryDirectory()), lists: &lists
        ) else { return false }

        let script = "do shell script \(appleScriptString(command)) with administrator privileges"

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", script]
        process.standardOutput = Pipe()
        process.standardError = Pipe()
        guard (try? process.run()) != nil else { return false }
        process.waitUntilExit()
        return process.terminationStatus == 0
    }

    /// Il comando `sh` per `runPrivileged`. I path passano da file di elenco
    /// scritti in `listDirectory` (aggiunti a `lists`), così nessuno di essi
    /// finisce dentro il comando: vengono interpolati solo nomi generati qui.
    func privilegedCommand(for removals: [PrivilegedRemoval],
                           listDirectory: URL,
                           lists: inout [URL]) -> String? {
        let trash = shellQuote(SafetyGuard.shared.trashPath)
        let bodies: [PrivilegedAction: String] = [
            // Un nome già presente nel Cestino riceve un numero, come nel Finder.
            .moveToTrash: "b=$(/usr/bin/basename \"$p\"); t=\(trash)/\"$b\"; n=2; "
                + "while [ -e \"$t\" ] || [ -L \"$t\" ]; do t=\(trash)/\"$b $n\"; n=$((n+1)); done; "
                + "/bin/mv -f \"$p\" \"$t\";",
            .removeTree: "/bin/rm -rf \"$p\";",
            .removeFiles: "if [ -d \"$p\" ] && [ ! -L \"$p\" ]; then "
                + "/usr/bin/find -x \"$p\" -type f -delete; else /bin/rm -f \"$p\"; fi;",
        ]

        let batch = UUID().uuidString
        var command = ""
        for action in [PrivilegedAction.moveToTrash, .removeTree, .removeFiles] {
            let paths = removals.filter { $0.action == action }.map(\.path)
            guard !paths.isEmpty, let body = bodies[action] else { continue }
            let list = listDirectory.appendingPathComponent("maccleaner-\(batch)-\(action.rawValue).list")
            guard (try? (paths.joined(separator: "\n") + "\n")
                    .write(to: list, atomically: true, encoding: .utf8)) != nil else { return nil }
            lists.append(list)
            command += "while IFS= read -r p || [ -n \"$p\" ]; do "
                + "[ -e \"$p\" ] || [ -L \"$p\" ] || continue; \(body) "
                + "done < \(shellQuote(list.path)); "
        }
        // L'esito di ogni path si verifica dopo, sul disco: un singolo errore
        // non deve far sembrare annullata l'intera richiesta.
        return command + "exit 0"
    }

    /// `command` come stringa AppleScript tra virgolette.
    func appleScriptString(_ command: String) -> String {
        let escaped = command
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
        return "\"\(escaped)\""
    }

    private func shellQuote(_ path: String) -> String {
        "'" + path.replacingOccurrences(of: "'", with: "'\\''") + "'"
    }

    /// Come `fileExists`, ma vero anche per un link simbolico il cui
    /// bersaglio non esiste più (`attributesOfItem` non segue il link).
    func itemExists(_ path: String) -> Bool {
        (try? fm.attributesOfItem(atPath: path)) != nil
    }

    /// Rimuove un path, spostandolo nel Cestino quando richiesto.
    func remove(path: String, useTrash: Bool) throws {
        if useTrash {
            try fm.trashItem(at: URL(fileURLWithPath: path), resultingItemURL: nil)
        } else {
            try fm.removeItem(atPath: path)
        }
    }
}
