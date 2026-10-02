import Foundation
import AppKit

// MARK: - SystemStats

struct SystemStats {
    var cpuUsage: Double = 0          // 0…1, all cores combined
    var cpuUser: Double = 0
    var cpuSystem: Double = 0

    var memoryTotal: Int64 = 0
    var memoryUsed: Int64 = 0
    var memoryApp: Int64 = 0
    var memoryWired: Int64 = 0
    var memoryCompressed: Int64 = 0
    var memoryCached: Int64 = 0

    var swapUsed: Int64 = 0
    var swapTotal: Int64 = 0

    var diskTotal: Int64 = 0
    var diskFree: Int64 = 0

    var loadAverage: [Double] = [0, 0, 0]
    var uptime: TimeInterval = 0
    var processCount: Int = 0
    var threadCount: Int = 0

    var memoryFraction: Double {
        guard memoryTotal > 0 else { return 0 }
        return Double(memoryUsed) / Double(memoryTotal)
    }

    var diskFraction: Double {
        guard diskTotal > 0 else { return 0 }
        return Double(diskTotal - diskFree) / Double(diskTotal)
    }

    /// Rough equivalent of Activity Monitor's memory-pressure gauge.
    var memoryPressure: Double {
        guard memoryTotal > 0 else { return 0 }
        return Double(memoryWired + memoryCompressed) / Double(memoryTotal)
    }

    var uptimeFormatted: String {
        let days = Int(uptime) / 86_400
        let hours = (Int(uptime) % 86_400) / 3_600
        let minutes = (Int(uptime) % 3_600) / 60
        if days > 0 { return "\(days)d \(hours)h" }
        if hours > 0 { return "\(hours)h \(minutes)m" }
        return "\(minutes)m"
    }
}

// MARK: - ProcessItem

struct ProcessItem: Identifiable, Hashable {
    let id: Int32          // pid
    let name: String
    let cpuPercent: Double
    let memoryBytes: Int64
    let isApplication: Bool
    var icon: NSImage?

    var memoryFormatted: String {
        ByteCountFormatter.string(fromByteCount: memoryBytes, countStyle: .memory)
    }

    static func == (lhs: ProcessItem, rhs: ProcessItem) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// MARK: - LaunchItem

/// A launchd job in one of the LaunchAgents / LaunchDaemons directories.
struct LaunchItem: Identifiable, Hashable {
    let id = UUID()
    let label: String
    let path: String
    let programPath: String?
    let scope: Scope
    let isEnabled: Bool
    /// The referenced binary no longer exists.
    let isOrphaned: Bool

    enum Scope: String {
        case user      // ~/Library/LaunchAgents
        case global    // /Library/LaunchAgents
        case daemon    // /Library/LaunchDaemons

        var titleKey: LKey {
            switch self {
            case .user:   return .launchScopeUser
            case .global: return .launchScopeGlobal
            case .daemon: return .launchScopeDaemon
            }
        }

        /// Only the user's own agents can be toggled without an admin prompt.
        var isEditable: Bool { self == .user }
    }

    static func == (lhs: LaunchItem, rhs: LaunchItem) -> Bool { lhs.path == rhs.path }
    func hash(into hasher: inout Hasher) { hasher.combine(path) }
}

// MARK: - MaintenanceTask

/// One-shot system maintenance commands, ported from MacOptimizer's
/// `OptimizationType` and mac-cleaner-cli's `maintenance` command.
enum MaintenanceTask: String, CaseIterable, Identifiable {
    case freeMemory
    case flushDNS
    case rebuildSpotlight
    case rebuildLaunchServices
    case clearFontCache
    case clearClipboard
    case clearRecentItems
    case restartFinder
    case restartDock
    case thinLocalSnapshots
    case quitBackgroundApps
    case emptyTrash

    var id: String { rawValue }

    var titleKey: LKey {
        switch self {
        case .freeMemory:           return .maintFreeMemory
        case .flushDNS:             return .maintFlushDNS
        case .rebuildSpotlight:     return .maintRebuildSpotlight
        case .rebuildLaunchServices:return .maintRebuildLaunchServices
        case .clearFontCache:       return .maintClearFontCache
        case .clearClipboard:       return .maintClearClipboard
        case .clearRecentItems:     return .maintClearRecentItems
        case .restartFinder:        return .maintRestartFinder
        case .restartDock:          return .maintRestartDock
        case .thinLocalSnapshots:   return .maintThinSnapshots
        case .quitBackgroundApps:   return .maintQuitBackgroundApps
        case .emptyTrash:           return .maintEmptyTrash
        }
    }

    var descKey: LKey {
        switch self {
        case .freeMemory:           return .maintFreeMemoryDesc
        case .flushDNS:             return .maintFlushDNSDesc
        case .rebuildSpotlight:     return .maintRebuildSpotlightDesc
        case .rebuildLaunchServices:return .maintRebuildLaunchServicesDesc
        case .clearFontCache:       return .maintClearFontCacheDesc
        case .clearClipboard:       return .maintClearClipboardDesc
        case .clearRecentItems:     return .maintClearRecentItemsDesc
        case .restartFinder:        return .maintRestartFinderDesc
        case .restartDock:          return .maintRestartDockDesc
        case .thinLocalSnapshots:   return .maintThinSnapshotsDesc
        case .quitBackgroundApps:   return .maintQuitBackgroundAppsDesc
        case .emptyTrash:           return .maintEmptyTrashDesc
        }
    }

    var icon: String {
        switch self {
        case .freeMemory:           return "memorychip"
        case .flushDNS:             return "network"
        case .rebuildSpotlight:     return "magnifyingglass"
        case .rebuildLaunchServices:return "arrow.triangle.2.circlepath"
        case .clearFontCache:       return "textformat"
        case .clearClipboard:       return "doc.on.clipboard"
        case .clearRecentItems:     return "clock.arrow.circlepath"
        case .restartFinder:        return "folder"
        case .restartDock:          return "dock.rectangle"
        case .thinLocalSnapshots:   return "camera.on.rectangle"
        case .quitBackgroundApps:   return "xmark.app"
        case .emptyTrash:           return "trash"
        }
    }

    /// Needs an authenticated `sudo`, shown to the user before running.
    var requiresAdmin: Bool {
        switch self {
        case .freeMemory, .flushDNS, .rebuildSpotlight, .clearFontCache, .thinLocalSnapshots:
            return true
        default:
            return false
        }
    }

    /// Marks the tasks that visibly disrupt the session while they run.
    var isDisruptive: Bool {
        switch self {
        case .restartFinder, .restartDock, .quitBackgroundApps, .rebuildSpotlight:
            return true
        default:
            return false
        }
    }
}

// MARK: - MaintenanceOutcome

struct MaintenanceOutcome: Identifiable {
    let id = UUID()
    let task: MaintenanceTask
    let success: Bool
    let message: String
    let date = Date()
}
