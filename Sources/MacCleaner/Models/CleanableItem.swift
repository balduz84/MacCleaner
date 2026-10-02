import Foundation
import AppKit   // NSImage for app icons

// MARK: - Category

enum CleanCategory: String, CaseIterable, Identifiable {
    case vsCode       = "vsCode"
    case cursor       = "cursor"
    case xcode        = "xcode"
    case simulators   = "simulators"
    case homebrew     = "homebrew"
    case nodeNpm      = "nodeNpm"
    case python       = "python"
    case browserCache = "browserCache"
    case downloads    = "downloads"
    case systemLogs   = "systemLogs"
    case iosBackups   = "iosBackups"
    case unusedApps   = "unusedApps"
    case orphanedData = "orphanedData"
    case systemCache  = "systemCache"
    case trash        = "trash"
    case docker       = "docker"
    case macosUpdates = "macosUpdates"
    case appState     = "appState"
    case jetbrains    = "jetbrains"
    case devLanguages = "devLanguages"
    case gitTmpPack   = "gitTmpPack"
    case languageFiles   = "languageFiles"
    case nodeModules     = "nodeModules"
    case gitWorktrees    = "gitWorktrees"
    case mailAttachments = "mailAttachments"
    case tempFiles       = "tempFiles"
    case launchAgents    = "launchAgents"
    case duplicates      = "duplicates"
    case largeFiles      = "largeFiles"
    case buildArtifacts  = "buildArtifacts"

    var id: String { rawValue }

    /// Localisation key for the category name
    var nameKey: LKey {
        switch self {
        case .vsCode:       return .catVSCode
        case .cursor:       return .catCursor
        case .xcode:        return .catXcode
        case .simulators:   return .catSimulators
        case .homebrew:     return .catHomebrew
        case .nodeNpm:      return .catNodeNpm
        case .python:       return .catPython
        case .browserCache: return .catBrowserCache
        case .downloads:    return .catDownloads
        case .systemLogs:   return .catSystemLogs
        case .iosBackups:   return .catiOSBackups
        case .unusedApps:   return .catUnusedApps
        case .orphanedData: return .catOrphanedData
        case .systemCache:  return .catSystemCache
        case .trash:        return .catTrash
        case .docker:       return .catDocker
        case .macosUpdates: return .catMacOSUpdates
        case .appState:     return .catAppState
        case .jetbrains:     return .catJetBrains
        case .devLanguages:  return .catDevLanguages
        case .gitTmpPack:    return .catGitTmpPack
        case .languageFiles:   return .catLanguageFiles
        case .nodeModules:     return .catNodeModules
        case .gitWorktrees:    return .catGitWorktrees
        case .mailAttachments: return .catMailAttachments
        case .tempFiles:       return .catTempFiles
        case .launchAgents:    return .catLaunchAgents
        case .duplicates:      return .catDuplicates
        case .largeFiles:      return .catLargeFiles
        case .buildArtifacts:  return .catBuildArtifacts
        }
    }

    /// Localisation key for the category description
    var descKey: LKey {
        switch self {
        case .vsCode:       return .descVSCode
        case .cursor:       return .descCursor
        case .xcode:        return .descXcode
        case .simulators:   return .descSimulators
        case .homebrew:     return .descHomebrew
        case .nodeNpm:      return .descNodeNpm
        case .python:       return .descPython
        case .browserCache: return .descBrowserCache
        case .downloads:    return .descDownloads
        case .systemLogs:   return .descSystemLogs
        case .iosBackups:   return .desciOSBackups
        case .unusedApps:   return .descUnusedApps
        case .orphanedData: return .descOrphanedData
        case .systemCache:  return .descSystemCache
        case .trash:        return .descTrash
        case .docker:       return .descDocker
        case .macosUpdates: return .descMacOSUpdates
        case .appState:     return .descAppState
        case .jetbrains:     return .descJetBrains
        case .devLanguages:  return .descDevLanguages
        case .gitTmpPack:    return .descGitTmpPack
        case .languageFiles:   return .descLanguageFiles
        case .nodeModules:     return .descNodeModules
        case .gitWorktrees:    return .descGitWorktrees
        case .mailAttachments: return .descMailAttachments
        case .tempFiles:       return .descTempFiles
        case .launchAgents:    return .descLaunchAgents
        case .duplicates:      return .descDuplicates
        case .largeFiles:      return .descLargeFiles
        case .buildArtifacts:  return .descBuildArtifacts
        }
    }

    func localizedName(lm: LanguageManager) -> String { lm[nameKey] }
    func localizedDescription(lm: LanguageManager) -> String { lm[descKey] }

    var icon: String {
        switch self {
        case .vsCode:        return "chevron.left.forwardslash.chevron.right"
        case .cursor:        return "cursorarrow.rays"
        case .xcode:         return "hammer.fill"
        case .simulators:    return "iphone.gen3"
        case .homebrew:      return "cup.and.saucer.fill"
        case .nodeNpm:       return "shippingbox.fill"
        case .python:        return "p.circle.fill"
        case .browserCache:  return "globe"
        case .downloads:     return "arrow.down.circle.fill"
        case .systemLogs:    return "doc.text.fill"
        case .iosBackups:    return "icloud.fill"
        case .unusedApps:    return "app.badge.fill"
        case .orphanedData:  return "questionmark.folder.fill"
        case .systemCache:   return "memorychip"
        case .trash:         return "trash.fill"
        case .docker:        return "cube.box.fill"
        case .macosUpdates:  return "arrow.down.circle.fill"
        case .appState:      return "apps.iphone.badge.plus"
        case .jetbrains:     return "hammer.circle.fill"
        case .devLanguages:  return "terminal.fill"
        case .gitTmpPack:    return "arrow.triangle.branch"
        case .languageFiles:   return "character.bubble.fill"
        case .nodeModules:     return "folder.badge.gearshape"
        case .gitWorktrees:    return "arrow.triangle.pull"
        case .mailAttachments: return "paperclip"
        case .tempFiles:       return "clock.badge.xmark"
        case .launchAgents:    return "bolt.badge.clock"
        case .duplicates:      return "doc.on.doc.fill"
        case .largeFiles:      return "shippingbox.and.arrow.backward.fill"
        case .buildArtifacts:  return "wrench.and.screwdriver.fill"
        }
    }

    var color: String {
        switch self {
        case .vsCode:        return "blue"
        case .cursor:        return "purple"
        case .xcode:         return "indigo"
        case .simulators:    return "teal"
        case .homebrew:      return "orange"
        case .nodeNpm:       return "green"
        case .python:        return "yellow"
        case .browserCache:  return "blue"
        case .downloads:     return "mint"
        case .systemLogs:    return "brown"
        case .iosBackups:    return "blue"
        case .unusedApps:    return "pink"
        case .orphanedData:  return "orange"
        case .systemCache:   return "gray"
        case .trash:         return "red"
        case .docker:        return "cyan"
        case .macosUpdates:  return "blue"
        case .appState:      return "gray"
        case .jetbrains:     return "orange"
        case .devLanguages:  return "teal"
        case .gitTmpPack:    return "brown"
        case .languageFiles:   return "purple"
        case .nodeModules:     return "green"
        case .gitWorktrees:    return "orange"
        case .mailAttachments: return "blue"
        case .tempFiles:       return "gray"
        case .launchAgents:    return "yellow"
        case .duplicates:      return "pink"
        case .largeFiles:      return "red"
        case .buildArtifacts:  return "indigo"
        }
    }

    /// English fallback description (used only if LanguageManager is unavailable)
    var fallbackDescription: String {
        switch self {
        case .vsCode:       return "HTTP cache, compiled extension data, logs, workspace storage"
        case .cursor:       return "Cache and logs from Cursor (VS Code fork)"
        case .xcode:        return "DerivedData, build archives and unused simulators"
        case .simulators:   return "Xcode simulator devices no longer needed"
        case .homebrew:     return "Homebrew downloaded packages and cache"
        case .nodeNpm:      return "npm cache, pnpm store and yarn cache"
        case .python:       return "pip cache and downloaded packages"
        case .browserCache: return "Cache from Safari, Chrome, Firefox and Brave"
        case .downloads:    return "Files > 100 MB in the Downloads folder"
        case .systemLogs:   return "Application logs, crash reports, system logs"
        case .iosBackups:   return "Local iPhone/iPad backups via Finder/iTunes"
        case .unusedApps:   return "Apps in /Applications not opened for more than 6 months"
        case .orphanedData: return "Folders from removed apps in Application Support, Caches, Containers"
        case .systemCache:  return "System and application cache"
        case .trash:        return "Files in the macOS Trash"
        case .docker:       return "Docker images, containers and volumes"
        case .macosUpdates: return "macOS installer files and firmware already applied"
        case .appState:     return "Saved application state and Resume data"
        case .jetbrains:    return "JetBrains IDEs cache, logs and Android emulator data"
        case .devLanguages: return "Rust, Go, Gradle, Maven, Flutter and Composer cache"
        case .gitTmpPack:   return "Orphaned Git temporary pack files left by interrupted gc/fetch operations"
        case .languageFiles:   return "Unused localisations (.lproj) inside installed applications"
        case .nodeModules:     return "node_modules folders of projects you have not touched in a long time"
        case .gitWorktrees:    return "Stale or orphaned Git worktrees left behind by feature checkouts"
        case .mailAttachments: return "Attachment copies saved by Mail outside the message store"
        case .tempFiles:       return "Temporary files in /tmp and /private/var/folders older than 2 days"
        case .launchAgents:    return "Launch agents that point at a binary that no longer exists"
        case .duplicates:      return "Byte-identical files in Downloads, Documents and Desktop"
        case .largeFiles:      return "Files above the size threshold across your personal folders"
        case .buildArtifacts:  return "Compiler output in your projects, rebuilt at the next build"
        }
    }
}

// MARK: - CleanableItem

struct CleanableItem: Identifiable {
    let id = UUID()
    let category: CleanCategory
    let displayName: String
    let path: String
    let isSafe: Bool          // true = sicuro da eliminare sempre
    var sizeBytes: Int64 = 0
    var isSelected: Bool = true
    var exists: Bool = false
    /// Ultima apertura (popolata per unusedApps e downloads)
    var lastUsedDate: Date? = nil
    /// Versione app (popolata per unusedApps)
    var appVersion: String? = nil
    /// Icona app (popolata per unusedApps)
    var appIcon: NSImage? = nil
    /// Se true, rimuove l'intero path (file singoli, .app bundle)
    var deleteEntireItem: Bool = false
    /// Path aggiuntivi rimossi insieme a `path` (es. tutte le .lproj di un'app)
    var additionalPaths: [String] = []
    /// Impostato a true se il sistema ha negato l'accesso durante la scansione
    var permissionDenied: Bool = false

    var sizeFormatted: String {
        ByteCountFormatter.string(fromByteCount: sizeBytes, countStyle: .file)
    }

    var lastUsedFormatted: String? {
        guard let date = lastUsedDate else { return nil }
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date())
    }

    /// Shown in the lists and counted in the totals. An empty folder has
    /// nothing to clean; an unreadable one stays visible so the lock explains
    /// why it cannot be selected.
    var isListed: Bool {
        exists && (sizeBytes > 0 || permissionDenied)
    }
}

// MARK: - Totals

extension Sequence where Element == CleanableItem {

    /// Total size, counting once an item that lies inside another item of the
    /// sequence (`~/Library/Caches` and `~/Library/Caches/Google/Chrome` are
    /// both catalogued, and summing them would report the cache twice).
    var deduplicatedBytes: Int64 {
        // Replacing "/" with a character that sorts before any other makes
        // every folder sort immediately before its own descendants.
        let keyed = map { ($0.path.replacingOccurrences(of: "/", with: "\u{1}"), $0.sizeBytes) }
            .sorted { $0.0 < $1.0 }
        var total: Int64 = 0
        var root: String? = nil
        for (key, bytes) in keyed {
            if let root, key.hasPrefix(root + "\u{1}") { continue }
            total += bytes
            root = key
        }
        return total
    }
}

// MARK: - SelectionState

/// Check state of a group of items (a category or the whole list).
enum SelectionState {
    case none, some, all
}

// MARK: - CleanResult

struct CleanResult: Equatable {
    /// Space actually given back to the volume, measured after the deletion.
    var bytesFreed: Int64 = 0
    /// Moved to the Trash: still on disk until the Trash is emptied.
    var bytesMovedToTrash: Int64 = 0
    var failures: [CleanFailure] = []
    /// Free space on the volume around the clean-up, the figure the user can
    /// check in Finder. Filled in by the store.
    var diskFreeBefore: Int64 = 0
    var diskFreeAfter: Int64 = 0

    /// True when Full Disk Access or an administrator password could help.
    var hasPermissionFailures: Bool { failures.contains(where: \.isPermission) }
}

struct CleanFailure: Hashable {
    let name: String
    let reason: String
    let isPermission: Bool
    /// What is still on disk after the attempt.
    let bytesLeft: Int64
}

// MARK: - ScanResult

struct ScanResult {
    var items: [CleanableItem]
    var totalBytes: Int64 { items.filter(\.isSelected).reduce(0) { $0 + $1.sizeBytes } }
    var scannedBytes: Int64 { items.reduce(0) { $0 + $1.sizeBytes } }
}

// MARK: - CleanProgress

struct CleanProgress {
    var completed: Int
    var total: Int
    var currentItem: String
    var bytesFreed: Int64

    var fraction: Double {
        guard total > 0 else { return 0 }
        return Double(completed) / Double(total)
    }
}
