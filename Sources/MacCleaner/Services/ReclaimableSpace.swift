import Foundation

// MARK: - HardLinkID

/// Identity of a regular file that has more than one name (hard link), or
/// `nil` for an ordinary file. Each name reports the full size, but the data
/// exists once.
struct HardLinkID: Hashable {
    let device: dev_t
    let inode: ino_t

    init?(path: String) {
        var info = stat()
        guard lstat(path, &info) == 0, info.st_nlink > 1,
              info.st_mode & S_IFMT == S_IFREG else { return nil }
        device = info.st_dev
        inode = info.st_ino
    }
}

// MARK: - ReclaimableSpace

/// Space that deleting a set of files would actually give back to the volume.
///
/// The allocated size of a file overstates it whenever APFS shares blocks
/// between clones (Finder duplicates, `cp -c`, and the `code_sign_clone`
/// copies Chrome leaves in /var/folders). A clone costs nothing on its own:
/// its blocks are released only when the last file sharing them is deleted.
/// Sixty-five clones of Chrome were reported as 97 GB, but deleting them gave
/// back 2.4 GB.
///
/// APFS tracks "pure" clones — files that share every block — with a clone id
/// and a count of how many files share it. A group of pure clones is counted
/// once, and only when the set being measured contains all of them; otherwise
/// a copy outside the set (the installed app, the clone that is kept) still
/// holds the blocks and deleting the rest frees nothing. Every other file
/// counts its allocated size, as before.
struct ReclaimableSpace {

    /// Resource keys `add(_:values:)` needs; prefetch them when enumerating.
    static let resourceKeys: [URLResourceKey] = [
        .totalFileAllocatedSizeKey, .fileAllocatedSizeKey, .mayShareFileContentKey, .isVolumeKey,
        .isRegularFileKey,
    ]

    private var exclusiveBytes: Int64 = 0
    /// Files with several names met so far: the space is taken once.
    private var hardLinks = Set<HardLinkID>()
    /// Pure clones met so far, by clone id.
    private var cloneGroups: [UInt64: (seen: UInt32, total: UInt32, bytes: Int64)] = [:]

    var bytes: Int64 {
        cloneGroups.values.reduce(exclusiveBytes) { sum, group in
            group.seen >= group.total ? sum + group.bytes : sum
        }
    }

    mutating func add(_ url: URL, values: URLResourceValues) {
        let allocated = Int64(values.totalFileAllocatedSize ?? values.fileAllocatedSize ?? 0)
        guard allocated > 0 else { return }

        // Rust's target folders are full of hard links: one file, two names.
        if values.isRegularFile == true, let link = HardLinkID(path: url.path),
           !hardLinks.insert(link).inserted {
            return
        }

        // The flag comes with the enumeration, so the extra system call is
        // only paid for files that really are clones.
        guard values.mayShareFileContent == true,
              let clone = Self.cloneAttributes(path: url.path),
              clone.refCount > 1 else {
            exclusiveBytes += allocated
            return
        }
        var group = cloneGroups[clone.cloneID] ?? (seen: 0, total: clone.refCount, bytes: allocated)
        group.seen += 1
        cloneGroups[clone.cloneID] = group
    }

    /// Adds a file or, recursively, everything inside a folder. Unreadable
    /// subfolders are skipped.
    mutating func add(path: String) {
        let url = URL(fileURLWithPath: path)
        let keys = Set(Self.resourceKeys + [.isDirectoryKey, .isSymbolicLinkKey])
        guard let values = try? url.resourceValues(forKeys: keys) else { return }

        guard values.isDirectory == true, values.isSymbolicLink != true else {
            add(url, values: values)
            return
        }
        guard let enumerator = FileManager.default.enumerator(
            at: url,
            includingPropertiesForKeys: Self.resourceKeys,
            options: [],
            errorHandler: { _, _ in true }   // continue past unreadable children
        ) else { return }

        for case let child as URL in enumerator {
            if SafetyGuard.cloudFolders.contains(child.path) {
                enumerator.skipDescendants()
                continue
            }
            guard let childValues = try? child.resourceValues(forKeys: Set(Self.resourceKeys)) else { continue }
            // A volume mounted inside the folder (simulator runtimes under
            // /Library/Developer) is neither on this disk nor deletable here.
            if childValues.isVolume == true {
                enumerator.skipDescendants()
                continue
            }
            add(child, values: childValues)
        }
    }

    /// Reclaimable bytes of several paths measured together, so clones spread
    /// across them are recognised as one group.
    static func of(_ paths: [String]) -> Int64 {
        var space = ReclaimableSpace()
        for path in paths { space.add(path: path) }
        return space.bytes
    }

    // MARK: APFS clone attributes

    struct CloneAttributes {
        let cloneID: UInt64
        /// Files sharing every block with this one, itself included.
        let refCount: UInt32
    }

    static func cloneAttributes(path: String) -> CloneAttributes? {
        let wanted = attrgroup_t(ATTR_CMNEXT_CLONEID | ATTR_CMNEXT_CLONE_REFCNT)
        var request = attrlist()
        request.bitmapcount = u_short(ATTR_BIT_MAP_COUNT)
        request.commonattr = attrgroup_t(ATTR_CMN_RETURNED_ATTRS)
        request.forkattr = wanted

        // u_int32 length, attribute_set_t, u_int64 clone id, u_int32 refcount
        var buffer = [UInt8](repeating: 0, count: 64)
        let status = buffer.withUnsafeMutableBytes { raw in
            getattrlist(path, &request, raw.baseAddress, raw.count,
                        UInt32(FSOPT_ATTR_CMN_EXTENDED | FSOPT_NOFOLLOW))
        }
        guard status == 0 else { return nil }

        return buffer.withUnsafeBytes { raw -> CloneAttributes? in
            let returned = raw.loadUnaligned(fromByteOffset: 4, as: attribute_set_t.self)
            // Volumes without clone tracking leave the attributes out.
            guard returned.forkattr & wanted == wanted else { return nil }
            let offset = 4 + MemoryLayout<attribute_set_t>.size
            return CloneAttributes(
                cloneID: raw.loadUnaligned(fromByteOffset: offset, as: UInt64.self),
                refCount: raw.loadUnaligned(fromByteOffset: offset + 8, as: UInt32.self))
        }
    }
}
