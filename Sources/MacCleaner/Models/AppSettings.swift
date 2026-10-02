import Foundation
import Combine

// MARK: - ScanOptions

/// Immutable snapshot of the user preferences that influence a scan.
/// Passed by value into the scanners so they never touch `UserDefaults`
/// (or the main actor) while running on a background task.
struct ScanOptions: Sendable {
    var unusedAppMonths: Int
    var downloadMinBytes: Int64
    var largeFileMinBytes: Int64
    var nodeModulesDaysOld: Int
    var worktreeDaysOld: Int
    var duplicateMinBytes: Int64

    var scanDuplicates: Bool
    var scanLanguageFiles: Bool
    var scanNodeModules: Bool
    var scanGitWorktrees: Bool
    var scanLargeFiles: Bool
    var scanTempFiles: Bool
    var scanBuildArtifacts: Bool

    /// Languages that must never be stripped from an app bundle.
    var keepLanguages: [String]

    static let `default` = ScanOptions(
        unusedAppMonths: 6,
        downloadMinBytes: 100_000_000,
        largeFileMinBytes: 500_000_000,
        nodeModulesDaysOld: 30,
        worktreeDaysOld: 7,
        duplicateMinBytes: 1_000_000,
        scanDuplicates: false,
        scanLanguageFiles: true,
        scanNodeModules: true,
        scanGitWorktrees: true,
        scanLargeFiles: true,
        scanTempFiles: true,
        scanBuildArtifacts: true,
        keepLanguages: ScanOptions.systemKeepLanguages()
    )

    /// English + Base are always kept, plus every language the user actually
    /// reads (from `AppleLanguages`), so we never strip a localisation in use.
    static func systemKeepLanguages() -> [String] {
        var keep: Set<String> = ["Base", "en", "English", "en_US", "en_GB"]
        let preferred = UserDefaults.standard.stringArray(forKey: "AppleLanguages") ?? []
        for tag in preferred.prefix(4) {
            // "it-IT" → "it", "it_IT"
            let base = tag.components(separatedBy: CharacterSet(charactersIn: "-_")).first ?? tag
            keep.insert(base)
            keep.insert(tag.replacingOccurrences(of: "-", with: "_"))
        }
        return Array(keep)
    }
}

// MARK: - AppSettings

/// Persisted user preferences.
///
/// `UserDefaults` is thread-safe, so `SafetyGuard` and the services can read
/// the raw keys directly from a background task; the `@Published` mirrors here
/// exist for the SwiftUI settings screen.
final class AppSettings: ObservableObject {

    static let shared = AppSettings()

    private let d = UserDefaults.standard

    enum Key {
        static let moveToTrash       = "moveToTrash"
        static let unusedAppMonths   = "unusedAppMonths"
        static let downloadMinMB     = "downloadMinMB"
        static let largeFileMinMB    = "largeFileMinMB"
        static let nodeModulesDays   = "nodeModulesDays"
        static let worktreeDays      = "worktreeDays"
        static let duplicateMinMB    = "duplicateMinMB"
        static let scanDuplicates    = "scanDuplicates"
        static let scanLanguageFiles = "scanLanguageFiles"
        static let scanNodeModules   = "scanNodeModules"
        static let scanGitWorktrees  = "scanGitWorktrees"
        static let scanLargeFiles    = "scanLargeFiles"
        static let scanTempFiles     = "scanTempFiles"
        static let scanBuildArtifacts = "scanBuildArtifacts"
        static let excludedPaths     = "excludedPaths"
        static let logDeletions      = "logDeletions"
    }

    // ── Safety ────────────────────────────────────────────────────────────

    /// When true every deletion goes to the Trash instead of being unlinked.
    @Published var moveToTrash: Bool { didSet { d.set(moveToTrash, forKey: Key.moveToTrash) } }

    /// When true every removal is appended to the deletion log.
    @Published var logDeletions: Bool { didSet { d.set(logDeletions, forKey: Key.logDeletions) } }

    /// Paths the user never wants touched. Matched as prefixes.
    @Published var excludedPaths: [String] { didSet { d.set(excludedPaths, forKey: Key.excludedPaths) } }

    // ── Thresholds ────────────────────────────────────────────────────────

    @Published var unusedAppMonths: Int   { didSet { d.set(unusedAppMonths, forKey: Key.unusedAppMonths) } }
    @Published var downloadMinMB: Int     { didSet { d.set(downloadMinMB, forKey: Key.downloadMinMB) } }
    @Published var largeFileMinMB: Int    { didSet { d.set(largeFileMinMB, forKey: Key.largeFileMinMB) } }
    @Published var nodeModulesDays: Int   { didSet { d.set(nodeModulesDays, forKey: Key.nodeModulesDays) } }
    @Published var worktreeDays: Int      { didSet { d.set(worktreeDays, forKey: Key.worktreeDays) } }
    @Published var duplicateMinMB: Int    { didSet { d.set(duplicateMinMB, forKey: Key.duplicateMinMB) } }

    // ── Optional (expensive) scanners ─────────────────────────────────────

    @Published var scanDuplicates: Bool    { didSet { d.set(scanDuplicates, forKey: Key.scanDuplicates) } }
    @Published var scanLanguageFiles: Bool { didSet { d.set(scanLanguageFiles, forKey: Key.scanLanguageFiles) } }
    @Published var scanNodeModules: Bool   { didSet { d.set(scanNodeModules, forKey: Key.scanNodeModules) } }
    @Published var scanGitWorktrees: Bool  { didSet { d.set(scanGitWorktrees, forKey: Key.scanGitWorktrees) } }
    @Published var scanLargeFiles: Bool    { didSet { d.set(scanLargeFiles, forKey: Key.scanLargeFiles) } }
    @Published var scanTempFiles: Bool     { didSet { d.set(scanTempFiles, forKey: Key.scanTempFiles) } }
    @Published var scanBuildArtifacts: Bool { didSet { d.set(scanBuildArtifacts, forKey: Key.scanBuildArtifacts) } }

    private init() {
        d.register(defaults: [
            Key.moveToTrash:       false,
            Key.logDeletions:      true,
            Key.unusedAppMonths:   6,
            Key.downloadMinMB:     100,
            Key.largeFileMinMB:    500,
            Key.nodeModulesDays:   30,
            Key.worktreeDays:      7,
            Key.duplicateMinMB:    1,
            Key.scanDuplicates:    false,
            Key.scanLanguageFiles: true,
            Key.scanNodeModules:   true,
            Key.scanGitWorktrees:  true,
            Key.scanLargeFiles:    true,
            Key.scanTempFiles:     true,
            Key.scanBuildArtifacts: true,
        ])

        moveToTrash       = d.bool(forKey: Key.moveToTrash)
        logDeletions      = d.bool(forKey: Key.logDeletions)
        excludedPaths     = d.stringArray(forKey: Key.excludedPaths) ?? []
        unusedAppMonths   = d.integer(forKey: Key.unusedAppMonths)
        downloadMinMB     = d.integer(forKey: Key.downloadMinMB)
        largeFileMinMB    = d.integer(forKey: Key.largeFileMinMB)
        nodeModulesDays   = d.integer(forKey: Key.nodeModulesDays)
        worktreeDays      = d.integer(forKey: Key.worktreeDays)
        duplicateMinMB    = d.integer(forKey: Key.duplicateMinMB)
        scanDuplicates    = d.bool(forKey: Key.scanDuplicates)
        scanLanguageFiles = d.bool(forKey: Key.scanLanguageFiles)
        scanNodeModules   = d.bool(forKey: Key.scanNodeModules)
        scanGitWorktrees  = d.bool(forKey: Key.scanGitWorktrees)
        scanLargeFiles    = d.bool(forKey: Key.scanLargeFiles)
        scanTempFiles     = d.bool(forKey: Key.scanTempFiles)
        scanBuildArtifacts = d.bool(forKey: Key.scanBuildArtifacts)
    }

    /// Value snapshot handed to the background scanners.
    func snapshot() -> ScanOptions {
        ScanOptions(
            unusedAppMonths:    max(1, unusedAppMonths),
            downloadMinBytes:   Int64(max(1, downloadMinMB)) * 1_000_000,
            largeFileMinBytes:  Int64(max(1, largeFileMinMB)) * 1_000_000,
            nodeModulesDaysOld: max(0, nodeModulesDays),
            worktreeDaysOld:    max(0, worktreeDays),
            duplicateMinBytes:  Int64(max(1, duplicateMinMB)) * 1_000_000,
            scanDuplicates:     scanDuplicates,
            scanLanguageFiles:  scanLanguageFiles,
            scanNodeModules:    scanNodeModules,
            scanGitWorktrees:   scanGitWorktrees,
            scanLargeFiles:     scanLargeFiles,
            scanTempFiles:      scanTempFiles,
            scanBuildArtifacts: scanBuildArtifacts,
            keepLanguages:      ScanOptions.systemKeepLanguages()
        )
    }

    func addExclusion(_ path: String) {
        let clean = (path as NSString).standardizingPath
        guard !clean.isEmpty, !excludedPaths.contains(clean) else { return }
        excludedPaths.append(clean)
    }

    func removeExclusion(_ path: String) {
        excludedPaths.removeAll { $0 == path }
    }
}
