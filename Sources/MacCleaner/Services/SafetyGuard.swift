import Foundation

// MARK: - SafetyGuard

/// Last line of defence before anything is removed from disk.
///
/// The scanners are deliberately broad (they walk `~/Documents`, `/Applications`
/// and `/private/var/folders`), so every delete goes through here first.
/// Ported from MacOptimizer's `SafetyGuard`, trimmed to the paths that actually
/// matter on a modern macOS install and extended with the user exclusion list.
final class SafetyGuard {

    static let shared = SafetyGuard()

    /// `~/.Trash`: whatever is inside can only be deleted permanently.
    let trashPath: String

    // MARK: Rules
    //
    // Built once in `init` rather than as `lazy var`s: the guard is queried
    // concurrently from the scanners' task groups, and lazy initialisation is
    // not thread-safe.

    /// Directories that may be neither removed nor emptied: their contents
    /// are the user's documents or live system state.
    private let protectedFolders: Set<String>

    /// Directories that may be emptied but must never be removed themselves.
    /// (A scanner producing one of these as a whole item is a bug.)
    private let emptiableFolders: Set<String>

    /// Nothing at or below these paths may ever be deleted.
    private let protectedSubtrees: [String]

    private init() {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        trashPath = Self.canonical(home + "/.Trash")

        protectedFolders = Set(([
            "/", "/System", "/Library", "/Applications", "/Users", "/Volumes",
            "/usr", "/bin", "/sbin", "/etc", "/var", "/private",
        ] + [
            "", "/Library", "/Applications", "/Documents", "/Desktop", "/Downloads",
            "/Movies", "/Music", "/Pictures", "/Public", "/Sites",
            "/Library/Application Support", "/Library/Containers",
            "/Library/Group Containers", "/Library/Preferences",
            "/Library/Developer", "/Library/LaunchAgents", "/Library/Mobile Documents",
            "/Library/Fonts",
        ].map { home + $0 }).map(Self.canonical))

        emptiableFolders = Set([
            "/tmp", "/Library/Caches", "/Library/Logs",
            home + "/Library/Caches", home + "/Library/Logs",
            home + "/Library/Saved Application State", home + "/.Trash",
        ].map(Self.canonical))

        protectedSubtrees = ([
            "/System",
            "/bin",
            "/sbin",
            "/usr/bin",
            "/usr/sbin",
            "/usr/lib",
            "/usr/libexec",
            "/Library/Apple",
            "/Library/Security",
            "/Library/Keychains",
            "/private/etc",
            "/private/var/db",
            "/private/var/root",
            "/private/var/vm",
        ] + [
            // Credentials and keys
            "/.ssh",
            "/.gnupg",
            "/.aws",
            "/.kube",
            "/.docker/config.json",
            "/Library/Keychains",
            // Password managers
            "/Library/Application Support/1Password",
            "/Library/Application Support/Bitwarden",
            "/Library/Application Support/KeePassXC",
            "/Library/Application Support/LastPass",
            "/Library/Group Containers/2BUA8C4S2C.com.1password",
            // Mail, Messages, Notes, Photos, iCloud
            "/Library/Mail",
            "/Library/Messages",
            "/Library/Application Support/AddressBook",
            "/Library/Group Containers/group.com.apple.notes",
            "/Library/Mobile Documents",
            // OneDrive, Google Drive, Dropbox: deleting here deletes in the cloud
            "/Library/CloudStorage",
            "/Pictures/Photos Library.photoslibrary",
            // Browser profiles that hold credentials and bookmarks
            "/Library/Safari/Bookmarks.plist",
            "/Library/Safari/History.db",
            "/Library/Application Support/Firefox/Profiles",
            // Anything the system needs to log the user in
            "/Library/Preferences/com.apple.loginwindow.plist",
            "/Library/Preferences/.GlobalPreferences.plist",
        ].map { home + $0 }).map(Self.canonical)
    }

    /// Preference files whose loss visibly breaks the desktop.
    private let protectedPreferenceFiles: Set<String> = [
        "com.apple.finder.plist",
        "com.apple.dock.plist",
        "com.apple.loginwindow.plist",
        "com.apple.systempreferences.plist",
        "com.apple.LaunchServices.plist",
        "com.apple.spaces.plist",
        "com.apple.controlcenter.plist",
        "com.apple.universalaccess.plist",
        "com.apple.symbolichotkeys.plist",
        "com.apple.HIToolbox.plist",
        "com.apple.sidebarlists.plist",
        "MobileMeAccounts.plist",
        ".GlobalPreferences.plist",
    ]

    // MARK: Privacy-gated locations

    /// Directory bundles whose contents macOS gates behind a TCC prompt.
    ///
    /// Walking into one during a background scan makes the system put up a
    /// permission dialog the user never asked for — and, because the app is
    /// ad-hoc signed, the grant does not survive the next rebuild, so the
    /// dialog comes back every time. None of this content is ever cleanable,
    /// so the automatic scans step over it instead. On the Storage tab the
    /// bytes are not lost: the "Other" bucket is derived from the volume total
    /// rather than by walking, so it absorbs them.
    static let privacyGatedBundleExtensions: Set<String> = [
        "photoslibrary", "photolibrary", "aplibrary",
        "musiclibrary", "tvlibrary", "imovielibrary", "theater",
    ]

    /// Folders that cloud services manage through File Provider: iCloud Drive
    /// and everything in ~/Library/CloudStorage (OneDrive, Google Drive,
    /// Dropbox…). Listing them goes through the provider: on a folder such as
    /// OneDrive's `.Trash` the call waited on it for more than ten minutes,
    /// so the walks never enter them.
    static let cloudFolders: Set<String> = {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        return [home + "/Library/CloudStorage", home + "/Library/Mobile Documents"]
    }()

    static func isCloudFolder(_ path: String) -> Bool {
        cloudFolders.contains { path == $0 || path.hasPrefix($0 + "/") }
    }

    /// True when `url` is a media library macOS protects behind a prompt.
    static func isPrivacyGated(_ url: URL) -> Bool {
        privacyGatedBundleExtensions.contains(url.pathExtension.lowercased())
    }

    static func isPrivacyGated(path: String) -> Bool {
        isPrivacyGated(URL(fileURLWithPath: path))
    }

    // MARK: Paths

    /// `/private/var/x`, `/private/etc/x` and `/private/tmp/x` are the same
    /// files as `/var/x`, `/etc/x` and `/tmp/x`, but `standardizingPath` only
    /// drops the `/private` prefix when the shorter path exists. Paths and rules
    /// are both reduced to the short form, otherwise `/private/etc/hosts`
    /// (which standardizes to `/etc/hosts`) slips past a `/private/etc` rule.
    ///
    /// The same goes for `/System/Volumes/Data/x`, the Data volume seen from
    /// its mount point: the firmlinks make it `/x` (Disk Analysis walks it to
    /// reach folders such as the downloaded macOS update).
    static func canonical(_ rawPath: String) -> String {
        var path = (rawPath as NSString).standardizingPath
        let dataVolume = "/System/Volumes/Data"
        if path == dataVolume {
            return "/"
        }
        if path.hasPrefix(dataVolume + "/") {
            path = String(path.dropFirst(dataVolume.count))
        }
        for prefix in ["/private/var", "/private/etc", "/private/tmp"]
        where path == prefix || path.hasPrefix(prefix + "/") {
            return String(path.dropFirst("/private".count))
        }
        return path
    }

    /// True when System Integrity Protection guards `path` (the `restricted`
    /// flag, as on /Library/Updates): not even an administrator can remove
    /// it, so asking for the password would be pointless.
    static func isSystemProtected(_ path: String) -> Bool {
        var info = stat()
        guard lstat(path, &info) == 0 else { return false }
        return info.st_flags & UInt32(SF_RESTRICTED) != 0
    }

    /// True for `~/.Trash` and everything inside it.
    func isInTrash(_ rawPath: String) -> Bool {
        let path = Self.canonical(rawPath)
        return path == trashPath || path.hasPrefix(trashPath + "/")
    }

    /// `/var/folders/xx/<id>/{0,C,T,X}` hold every user's live sockets, the
    /// Launch Services database and each app's caches. Only entries *inside*
    /// those per-user folders may be touched, never the folders themselves.
    private func isPerUserFolderRoot(_ path: String) -> Bool {
        guard path == "/var/folders" || path.hasPrefix("/var/folders/") else { return false }
        // var, folders, xx, <id>, T
        return path.split(separator: "/").count <= 5
    }

    // MARK: Queries

    /// Why `path` must not be deleted, or `nil` when it is fine to remove.
    ///
    /// - Parameter emptyingOnly: `true` when only the *contents* of `path` are
    ///   removed and the folder itself survives. Cache and log directories such
    ///   as `~/Library/Caches` are protected against removal but are meant to be
    ///   emptied, so that one rule is relaxed; everything else still applies.
    func blockReason(for rawPath: String, emptyingOnly: Bool = false) -> String? {
        let path = Self.canonical(rawPath)

        if path.isEmpty || path == "/" {
            return "root volume"
        }
        if protectedFolders.contains(path) {
            return "protected system or user folder"
        }
        if !emptyingOnly, emptiableFolders.contains(path) {
            return "protected system or user folder"
        }
        if isPerUserFolderRoot(path) {
            return "per-user system folder"
        }
        if Self.isSystemProtected(path) {
            return "protected by System Integrity Protection"
        }
        for subtree in protectedSubtrees where path == subtree || path.hasPrefix(subtree + "/") {
            return "protected data (\((subtree as NSString).lastPathComponent))"
        }
        if protectedPreferenceFiles.contains((path as NSString).lastPathComponent) {
            return "critical system preference"
        }
        // The app must never delete itself.
        if path == Self.canonical(Bundle.main.bundlePath) {
            return "Mac Cleaner itself"
        }
        for excluded in userExclusions() where path == excluded || path.hasPrefix(excluded + "/") {
            return "excluded in Settings"
        }
        return nil
    }

    func isProtected(_ path: String) -> Bool {
        blockReason(for: path) != nil
    }

    /// Filters a scan result so protected paths never reach the UI.
    func filter(_ items: [CleanableItem]) -> [CleanableItem] {
        items.filter { item in
            blockReason(for: item.path, emptyingOnly: !item.deleteEntireItem) == nil
        }
    }

    /// Read straight from `UserDefaults` (thread-safe) so the guard works from
    /// any background task without hopping to the main actor.
    private func userExclusions() -> [String] {
        (UserDefaults.standard.stringArray(forKey: AppSettings.Key.excludedPaths) ?? [])
            .map(Self.canonical)
            .filter { !$0.isEmpty }
    }
}
