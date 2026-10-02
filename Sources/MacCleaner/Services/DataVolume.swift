import Foundation

// MARK: - DataVolume

/// The Data volume: everything on the startup disk that is not macOS itself
/// (the System, Preboot, Recovery and VM volumes).
enum DataVolume {

    static let mountPoint = "/System/Volumes/Data"

    /// Top-level folders of the Data volume, each with the path the user
    /// knows: `/Applications` rather than `/System/Volumes/Data/Applications`
    /// whenever a firmlink makes them the same folder.
    ///
    /// Starting from the volume instead of a fixed list leaves nothing out —
    /// Homebrew in /opt, the system assets, a downloaded macOS update. `Users`
    /// is left to the caller (other accounts are not readable), `Volumes` only
    /// holds mount points, and the hidden system folders cannot be read.
    static func topLevelFolders() -> [(name: String, path: String)] {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: mountPoint)) ?? []
        return names.sorted().compactMap { name in
            guard !name.hasPrefix("."), name != "Users", name != "Volumes" else { return nil }
            let onVolume = mountPoint + "/" + name
            let short = "/" + name
            return (name, isSameItem(short, onVolume) ? short : onVolume)
        }
    }

    /// Bytes the Data volume uses, as `df` reports it.
    static func usedBytes() -> Int64? {
        var info = statfs()
        guard statfs(mountPoint, &info) == 0 else { return nil }
        return (Int64(info.f_blocks) - Int64(info.f_bfree)) * Int64(info.f_bsize)
    }

    private static func isSameItem(_ a: String, _ b: String) -> Bool {
        var first = stat(), second = stat()
        guard stat(a, &first) == 0, stat(b, &second) == 0 else { return false }
        return first.st_dev == second.st_dev && first.st_ino == second.st_ino
    }
}
