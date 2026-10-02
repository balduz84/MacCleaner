import Foundation
import AppKit

// MARK: - MaintenanceService
//
// One-shot system maintenance commands (MacOptimizer's "System Optimizer" plus
// mac-cleaner-cli's `maintenance`) and management of the launchd start-up items.

final class MaintenanceService {

    static let shared = MaintenanceService()
    private let fm = FileManager.default

    private init() {}

    // MARK: - Tasks

    func run(_ task: MaintenanceTask) async -> MaintenanceOutcome {
        switch task {
        case .clearClipboard:
            await MainActor.run { NSPasteboard.general.clearContents() }
            return MaintenanceOutcome(task: task, success: true, message: "Clipboard cleared")

        case .quitBackgroundApps:
            let count = await quitBackgroundApps()
            return MaintenanceOutcome(task: task, success: true,
                                      message: "\(count) background app(s) asked to quit")

        case .emptyTrash:
            return emptyTrash()

        case .restartFinder:
            return shell("/usr/bin/killall", ["Finder"], task: task, success: "Finder restarted")

        case .restartDock:
            return shell("/usr/bin/killall", ["Dock"], task: task, success: "Dock restarted")

        case .rebuildLaunchServices:
            let lsregister = "/System/Library/Frameworks/CoreServices.framework/Frameworks/"
                + "LaunchServices.framework/Support/lsregister"
            return shell(lsregister,
                         ["-kill", "-r", "-domain", "local", "-domain", "system", "-domain", "user"],
                         task: task, success: "Launch Services database rebuilt")

        case .clearRecentItems:
            return clearRecentItems()

        case .freeMemory:
            return admin("/usr/sbin/purge", task: task, success: "Inactive memory released")

        case .flushDNS:
            return admin("/usr/bin/dscacheutil -flushcache && /usr/bin/killall -HUP mDNSResponder",
                         task: task, success: "DNS cache flushed")

        case .rebuildSpotlight:
            return admin("/usr/bin/mdutil -E /", task: task,
                         success: "Spotlight is reindexing (this takes a while)")

        case .clearFontCache:
            return admin("/usr/bin/atsutil databases -remove", task: task,
                         success: "Font cache cleared — restart recommended")

        case .thinLocalSnapshots:
            return admin("/usr/bin/tmutil thinlocalsnapshots / 100000000000 4", task: task,
                         success: "Local Time Machine snapshots thinned")
        }
    }

    // MARK: Individual implementations

    private func quitBackgroundApps() async -> Int {
        await MainActor.run {
            let protected: Set<String> = [
                "com.apple.finder", "com.apple.dock", "com.apple.SystemUIServer",
                "com.apple.loginwindow", "com.apple.WindowServer",
                "com.apple.controlcenter", "com.apple.notificationcenterui",
                "com.apple.TextInputMenuAgent", "com.apple.Spotlight",
            ]
            let frontmost = NSWorkspace.shared.frontmostApplication
            var quit = 0

            for app in NSWorkspace.shared.runningApplications {
                guard let bundleID = app.bundleIdentifier else { continue }
                if protected.contains(bundleID) { continue }
                if bundleID == Bundle.main.bundleIdentifier { continue }
                if app == frontmost { continue }
                if app.activationPolicy != .regular { continue }
                if app.terminate() { quit += 1 }
            }
            return quit
        }
    }

    private func emptyTrash() -> MaintenanceOutcome {
        let trash = fm.homeDirectoryForCurrentUser.appendingPathComponent(".Trash")
        guard let entries = try? fm.contentsOfDirectory(atPath: trash.path) else {
            return MaintenanceOutcome(task: .emptyTrash, success: false, message: "Trash not readable")
        }
        var freed: Int64 = 0
        var failed = 0
        for entry in entries {
            let path = trash.appendingPathComponent(entry).path
            let size = CleanerService.shared.sizeOnDisk(at: path)
            do {
                try fm.removeItem(atPath: path)
                freed += size
            } catch {
                failed += 1
            }
        }
        let freedText = ByteCountFormatter.string(fromByteCount: freed, countStyle: .file)
        return MaintenanceOutcome(
            task: .emptyTrash,
            success: failed == 0,
            message: failed == 0 ? "Trash emptied — \(freedText) freed"
                                 : "\(freedText) freed, \(failed) item(s) could not be removed"
        )
    }

    private func clearRecentItems() -> MaintenanceOutcome {
        let base = fm.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/com.apple.sharedfilelist")
        guard let entries = try? fm.contentsOfDirectory(atPath: base.path) else {
            return MaintenanceOutcome(task: .clearRecentItems, success: false,
                                      message: "No recent-items list found")
        }
        var removed = 0
        for entry in entries where entry.contains("RecentDocuments")
                                || entry.contains("RecentApplications")
                                || entry.contains("RecentServers") {
            if (try? fm.removeItem(atPath: base.appendingPathComponent(entry).path)) != nil {
                removed += 1
            }
        }
        return MaintenanceOutcome(task: .clearRecentItems, success: true,
                                  message: "\(removed) recent-items list(s) cleared")
    }

    // MARK: - Command runners

    private func shell(_ executable: String,
                       _ arguments: [String],
                       task: MaintenanceTask,
                       success: String) -> MaintenanceOutcome {
        guard fm.isExecutableFile(atPath: executable) else {
            return MaintenanceOutcome(task: task, success: false,
                                      message: "\(executable) not available on this system")
        }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe

        do {
            try process.run()
        } catch {
            return MaintenanceOutcome(task: task, success: false, message: error.localizedDescription)
        }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()

        if process.terminationStatus == 0 {
            return MaintenanceOutcome(task: task, success: true, message: success)
        }
        let output = String(data: data, encoding: .utf8)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return MaintenanceOutcome(task: task, success: false,
                                  message: output.isEmpty ? "Command failed" : output)
    }

    /// Runs a shell command behind the standard macOS authorisation dialog.
    /// The user sees exactly which command is about to run and can cancel.
    private func admin(_ command: String,
                       task: MaintenanceTask,
                       success: String) -> MaintenanceOutcome {
        let escaped = command.replacingOccurrences(of: "\\", with: "\\\\")
                             .replacingOccurrences(of: "\"", with: "\\\"")
        let script = "do shell script \"\(escaped)\" with administrator privileges"

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", script]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe

        do {
            try process.run()
        } catch {
            return MaintenanceOutcome(task: task, success: false, message: error.localizedDescription)
        }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()

        if process.terminationStatus == 0 {
            return MaintenanceOutcome(task: task, success: true, message: success)
        }
        let output = String(data: data, encoding: .utf8) ?? ""
        // -128 is the AppleScript code for "user cancelled".
        if output.contains("-128") || output.localizedCaseInsensitiveContains("cancel") {
            return MaintenanceOutcome(task: task, success: false, message: "Cancelled")
        }
        return MaintenanceOutcome(task: task, success: false,
                                  message: output.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    // MARK: - Start-up items

    func scanLaunchItems() async -> [LaunchItem] {
        let home = fm.homeDirectoryForCurrentUser.path
        let sources: [(String, LaunchItem.Scope)] = [
            ("\(home)/Library/LaunchAgents", .user),
            ("/Library/LaunchAgents",        .global),
            ("/Library/LaunchDaemons",       .daemon),
        ]

        var items: [LaunchItem] = []
        for (directory, scope) in sources {
            guard let entries = try? fm.contentsOfDirectory(atPath: directory) else { continue }
            for entry in entries where entry.hasSuffix(".plist") || entry.hasSuffix(".plist.disabled") {
                let path = "\(directory)/\(entry)"
                let enabled = entry.hasSuffix(".plist")
                let program = CleanerService.shared.launchdProgramPath(plistPath: path)
                let label = entry
                    .replacingOccurrences(of: ".plist.disabled", with: "")
                    .replacingOccurrences(of: ".plist", with: "")

                let orphaned: Bool = {
                    guard let program, program.hasPrefix("/") else { return false }
                    return !fm.fileExists(atPath: program)
                }()

                items.append(LaunchItem(label: label, path: path, programPath: program,
                                        scope: scope, isEnabled: enabled, isOrphaned: orphaned))
            }
        }
        return items.sorted {
            if $0.isOrphaned != $1.isOrphaned { return $0.isOrphaned }
            return $0.label.localizedCaseInsensitiveCompare($1.label) == .orderedAscending
        }
    }

    /// Enables or disables a user agent by renaming it and (un)loading it.
    /// Only `~/Library/LaunchAgents` is writable without admin rights.
    @discardableResult
    func toggle(_ item: LaunchItem) -> Bool {
        guard item.scope.isEditable else { return false }
        let url = URL(fileURLWithPath: item.path)
        let target: URL = item.isEnabled
            ? url.appendingPathExtension("disabled")
            : url.deletingPathExtension()          // strip ".disabled"

        if item.isEnabled {
            _ = launchctl(["unload", "-w", item.path])
        }
        do {
            try fm.moveItem(at: url, to: target)
        } catch {
            return false
        }
        if !item.isEnabled {
            _ = launchctl(["load", "-w", target.path])
        }
        return true
    }

    /// Unloads the job and moves its plist to the Trash.
    @discardableResult
    func remove(_ item: LaunchItem) -> Bool {
        guard item.scope.isEditable else { return false }
        if item.isEnabled { _ = launchctl(["unload", "-w", item.path]) }
        do {
            try fm.trashItem(at: URL(fileURLWithPath: item.path), resultingItemURL: nil)
            DeletionLogService.shared.append(DeletionRecord(
                date: Date(), path: item.path, displayName: item.label,
                source: "startup-items",
                bytes: CleanerService.shared.sizeOnDisk(at: item.path),
                movedToTrash: true, succeeded: true))
            return true
        } catch {
            return false
        }
    }

    @discardableResult
    private func launchctl(_ arguments: [String]) -> Bool {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/launchctl")
        process.arguments = arguments
        process.standardOutput = Pipe()
        process.standardError = Pipe()
        guard (try? process.run()) != nil else { return false }
        process.waitUntilExit()
        return process.terminationStatus == 0
    }
}
