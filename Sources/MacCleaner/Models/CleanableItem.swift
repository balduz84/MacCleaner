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
        case .appState:     return .catAppState        case .jetbrains:     return .catJetBrains
        case .devLanguages:  return .catDevLanguages
        case .gitTmpPack:    return .catGitTmpPack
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
        case .appState:     return .descAppState        case .jetbrains:     return .descJetBrains
        case .devLanguages:  return .descDevLanguages
        case .gitTmpPack:    return .descGitTmpPack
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
    /// Impostato a true se il sistema ha negato l'accesso durante la scansione
    var permissionDenied: Bool = false

    var sizeFormatted: String {
        ByteCountFormatter.string(fromByteCount: sizeBytes, countStyle: .file)
    }

    var lastUsedFormatted: String? {
        guard let date = lastUsedDate else { return nil }
        // distantPast = Spotlight lost the date but we know it was opened once
        if date == Date.distantPast { return "Opened (date unknown)" }
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - CleanResult

struct CleanResult {
    var bytesFreed: Int64
    var skippedItems: [String]   // displayName degli item saltati per errore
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
