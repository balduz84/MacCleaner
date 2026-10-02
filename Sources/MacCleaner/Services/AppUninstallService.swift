import Foundation
import AppKit

// MARK: - AppUninstallService
//
// Ported from MacOptimizer's AppScanner + ResidualFileScanner + FileRemover.
// Dragging an app to the Trash leaves its preferences, containers, caches and
// launch agents behind; this finds them and removes the whole set.

final class AppUninstallService {

    static let shared = AppUninstallService()
    private let fm = FileManager.default
    private var home: String { fm.homeDirectoryForCurrentUser.path }

    private init() {}

    // MARK: - Installed applications

    func scanInstalledApps() async -> [InstalledApp] {
        var urls: [URL] = []
        for root in CleanerService.shared.applicationSearchPaths() {
            guard let entries = try? fm.contentsOfDirectory(atPath: root) else { continue }
            for entry in entries where entry.hasSuffix(".app") {
                urls.append(URL(fileURLWithPath: "\(root)/\(entry)"))
            }
        }
        // /Applications/Utilities is inside /Applications; drop the duplicates.
        var seen = Set<String>()
        urls = urls.filter { seen.insert($0.path).inserted }

        return await withTaskGroup(of: InstalledApp?.self) { group in
            for url in urls {
                group.addTask { [self] in await makeInstalledApp(url: url) }
            }
            var apps: [InstalledApp] = []
            for await app in group { if let app { apps.append(app) } }
            return apps.sorted { $0.sizeBytes > $1.sizeBytes }
        }
    }

    private func makeInstalledApp(url: URL) async -> InstalledApp? {
        let infoPlist = url.appendingPathComponent("Contents/Info.plist")
        var bundleID: String?
        var version: String?

        if let data = fm.contents(atPath: infoPlist.path),
           let plist = try? PropertyListSerialization.propertyList(
               from: data, options: [], format: nil) as? [String: Any] {
            bundleID = plist["CFBundleIdentifier"] as? String
            version  = (plist["CFBundleShortVersionString"] as? String)
                    ?? (plist["CFBundleVersion"] as? String)
        }

        let isApple = (bundleID?.hasPrefix("com.apple.") ?? false)
            || url.path.hasPrefix("/System/")

        let name = url.deletingPathExtension().lastPathComponent
        let icon = await MainActor.run { NSWorkspace.shared.icon(forFile: url.path) }

        return InstalledApp(
            name: name,
            bundleID: bundleID,
            path: url.path,
            version: version,
            sizeBytes: CleanerService.shared.sizeOnDisk(at: url.path),
            lastUsedDate: CleanerService.shared.lastUsedDate(appURL: url, bundleID: bundleID),
            icon: icon,
            isAppleApp: isApple
        )
    }

    // MARK: - Last used

    // MARK: - Residual files

    /// Everything the app scattered around `~/Library`, plus the bundle itself.
    func scanResiduals(for app: InstalledApp) async -> [ResidualFile] {
        var files: [ResidualFile] = []

        // The bundle is always the first row so the user can uninstall the app
        // and its leftovers, or only the leftovers.
        files.append(ResidualFile(
            name: (app.path as NSString).lastPathComponent,
            path: app.path,
            kind: .application,
            sizeBytes: app.sizeBytes
        ))

        let locations: [(String, ResidualKind)] = [
            ("\(home)/Library/Preferences",              .preferences),
            ("\(home)/Library/Preferences/ByHost",       .preferences),
            ("\(home)/Library/Application Support",      .applicationSupport),
            ("\(home)/Library/Caches",                   .caches),
            ("\(home)/Library/HTTPStorages",             .httpStorages),
            ("\(home)/Library/Logs",                     .logs),
            ("\(home)/Library/Logs/DiagnosticReports",   .crashReports),
            ("\(home)/Library/Saved Application State",  .savedState),
            ("\(home)/Library/Containers",               .containers),
            ("\(home)/Library/Group Containers",         .groupContainers),
            ("\(home)/Library/Cookies",                  .cookies),
            ("\(home)/Library/LaunchAgents",             .launchAgents),
            ("\(home)/Library/WebKit",                   .webKit),
            ("/Library/Application Support",             .applicationSupport),
            ("/Library/Caches",                          .caches),
            ("/Library/LaunchAgents",                    .launchAgents),
            ("/Library/LaunchDaemons",                   .launchAgents),
            ("/Library/Preferences",                     .preferences),
        ]

        var seen = Set<String>([app.path])
        for (directory, kind) in locations {
            for match in matches(in: directory, app: app, kind: kind) {
                guard seen.insert(match.path).inserted else { continue }
                files.append(match)
            }
        }

        return files.sorted { a, b in
            if a.kind == .application { return true }
            if b.kind == .application { return false }
            return a.sizeBytes > b.sizeBytes
        }
    }

    /// Entries of `directory` that belong to `app`.
    ///
    /// Bundle-ID matching is authoritative. Name matching is deliberately
    /// strict — a bare `contains` would let "Notes" swallow "Notes Widget" and
    /// half of `~/Library/Caches`.
    private func matches(in directory: String, app: InstalledApp, kind: ResidualKind) -> [ResidualFile] {
        guard let entries = try? fm.contentsOfDirectory(atPath: directory) else { return [] }

        let bundleID = app.bundleID?.lowercased()
        let appName  = app.name.lowercased()
        // Vendor prefix: "com.microsoft.VSCode" → "com.microsoft"
        let vendorPrefix: String? = {
            guard let id = bundleID else { return nil }
            let parts = id.components(separatedBy: ".")
            return parts.count >= 3 ? parts.prefix(2).joined(separator: ".") : nil
        }()

        var results: [ResidualFile] = []
        for entry in entries {
            let lower = entry.lowercased()
            let stem  = (lower as NSString).deletingPathExtension
            var isMatch = false

            if let id = bundleID {
                // com.acme.App.plist / com.acme.App.savedState / com.acme.App
                if stem == id || lower == id || lower.hasPrefix(id + ".") { isMatch = true }
                // group.com.acme.App, 1A2B3CD4E5.com.acme.App
                if !isMatch, lower.contains(id) { isMatch = true }
            }
            // Only fall back to the display name for folder-style leftovers
            // ("~/Library/Application Support/Slack"), and only when the name
            // is distinctive enough to be safe.
            if !isMatch, appName.count >= 4, stem == appName { isMatch = true }

            // A vendor folder is a match only when it is the vendor's own id,
            // never a shared one such as "Google" or "Microsoft".
            if !isMatch, let vendor = vendorPrefix, stem == vendor { isMatch = true }

            guard isMatch else { continue }

            let full = "\(directory)/\(entry)"
            guard SafetyGuard.shared.blockReason(for: full) == nil else { continue }

            var file = ResidualFile(
                name: entry,
                path: full,
                kind: kind,
                sizeBytes: CleanerService.shared.sizeOnDisk(at: full)
            )
            // Containers and Application Support may hold documents the user
            // wants to keep; make removing them a conscious choice.
            file.isSelected = !kind.isUserData
            results.append(file)
        }
        return results
    }

    // MARK: - Uninstall

    /// Moves every selected path to the Trash (never an unlink: an uninstall
    /// must stay recoverable) and records the operation in the deletion log.
    func uninstall(app: InstalledApp, residuals: [ResidualFile]) async -> UninstallResult {
        var freed: Int64 = 0
        var removed = 0
        var failed: [String] = []
        var log: [DeletionRecord] = []

        // Le app del Mac App Store appartengono a root: l'utente non può
        // spostarle da solo. Vengono raccolte e ritentate insieme, con una
        // sola richiesta di autorizzazione.
        var needsAuthorization: [ResidualFile] = []

        for file in residuals where file.isSelected {
            if let reason = SafetyGuard.shared.blockReason(for: file.path) {
                failed.append("\(file.name) — \(reason)")
                continue
            }
            do {
                try fm.trashItem(at: URL(fileURLWithPath: file.path), resultingItemURL: nil)
                freed += file.sizeBytes
                removed += 1
                log.append(DeletionRecord(date: Date(), path: file.path, displayName: file.name,
                                          source: "uninstaller:\(app.name)", bytes: file.sizeBytes,
                                          movedToTrash: true, succeeded: true))
            } catch {
                if CleanerService.shared.isPermissionError(error) {
                    needsAuthorization.append(file)
                } else {
                    failed.append(file.name)
                    log.append(DeletionRecord(date: Date(), path: file.path, displayName: file.name,
                                              source: "uninstaller:\(app.name)", bytes: file.sizeBytes,
                                              movedToTrash: true, succeeded: false))
                }
            }
        }

        if !needsAuthorization.isEmpty {
            let moved = CleanerService.shared.authenticatedMoveToTrash(
                paths: needsAuthorization.map(\.path))
            for file in needsAuthorization {
                let succeeded = moved.contains(file.path)
                if succeeded {
                    freed += file.sizeBytes
                    removed += 1
                } else {
                    failed.append(file.name)
                }
                log.append(DeletionRecord(date: Date(), path: file.path, displayName: file.name,
                                          source: "uninstaller:\(app.name)", bytes: file.sizeBytes,
                                          movedToTrash: true, succeeded: succeeded))
            }
        }

        DeletionLogService.shared.append(log)
        return UninstallResult(bytesFreed: freed, removed: removed, failed: failed)
    }
}
