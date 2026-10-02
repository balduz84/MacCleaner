import Foundation
import AppKit

// MARK: - InstalledApp

struct InstalledApp: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let bundleID: String?
    let path: String
    let version: String?
    var sizeBytes: Int64 = 0
    var lastUsedDate: Date?
    var icon: NSImage?
    /// Bundled with macOS — never offered for removal.
    let isAppleApp: Bool

    var sizeFormatted: String {
        ByteCountFormatter.string(fromByteCount: sizeBytes, countStyle: .file)
    }

    var lastUsedFormatted: String {
        guard let date = lastUsedDate, date != .distantPast else { return "—" }
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .abbreviated
        return f.localizedString(for: date, relativeTo: Date())
    }

    static func == (lhs: InstalledApp, rhs: InstalledApp) -> Bool { lhs.path == rhs.path }
    func hash(into hasher: inout Hasher) { hasher.combine(path) }
}

// MARK: - ResidualKind

enum ResidualKind: String, CaseIterable, Identifiable {
    case application       // the .app bundle itself
    case preferences
    case applicationSupport
    case caches
    case httpStorages
    case logs
    case crashReports
    case savedState
    case containers
    case groupContainers
    case cookies
    case launchAgents
    case webKit

    var id: String { rawValue }

    var titleKey: LKey {
        switch self {
        case .application:        return .resApplication
        case .preferences:        return .resPreferences
        case .applicationSupport: return .resApplicationSupport
        case .caches:             return .resCaches
        case .httpStorages:       return .resHTTPStorages
        case .logs:               return .resLogs
        case .crashReports:       return .resCrashReports
        case .savedState:         return .resSavedState
        case .containers:         return .resContainers
        case .groupContainers:    return .resGroupContainers
        case .cookies:            return .resCookies
        case .launchAgents:       return .resLaunchAgents
        case .webKit:             return .resWebKit
        }
    }

    var icon: String {
        switch self {
        case .application:        return "app.fill"
        case .preferences:        return "slider.horizontal.3"
        case .applicationSupport: return "folder.fill"
        case .caches:             return "memorychip"
        case .httpStorages:       return "network"
        case .logs:               return "doc.text.fill"
        case .crashReports:       return "exclamationmark.triangle.fill"
        case .savedState:         return "clock.arrow.circlepath"
        case .containers:         return "shippingbox.fill"
        case .groupContainers:    return "square.stack.3d.up.fill"
        case .cookies:            return "checkerboard.shield"
        case .launchAgents:       return "bolt.fill"
        case .webKit:             return "safari.fill"
        }
    }

    /// Losing these costs the user real data, so they start unselected.
    var isUserData: Bool {
        switch self {
        case .containers, .groupContainers, .applicationSupport: return true
        default: return false
        }
    }
}

// MARK: - ResidualFile

struct ResidualFile: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let path: String
    let kind: ResidualKind
    var sizeBytes: Int64
    var isSelected: Bool = true

    var sizeFormatted: String {
        ByteCountFormatter.string(fromByteCount: sizeBytes, countStyle: .file)
    }

    static func == (lhs: ResidualFile, rhs: ResidualFile) -> Bool { lhs.path == rhs.path }
    func hash(into hasher: inout Hasher) { hasher.combine(path) }
}

// MARK: - UninstallResult

struct UninstallResult {
    var bytesFreed: Int64
    var removed: Int
    var failed: [String]
}
