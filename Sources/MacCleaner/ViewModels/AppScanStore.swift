import Foundation
import SwiftUI

// MARK: - AppScanStore
//
// Single source of truth for all scan data.
// Replaces the separate CleanerViewModel + StorageViewModel: one call to scan()
// populates both the Clean tab and the Storage tab simultaneously.
// Injected as @EnvironmentObject from ContentView.

@MainActor
final class AppScanStore: ObservableObject {

    // ── Clean tab state ───────────────────────────────────────────────────
    @Published var items: [CleanableItem] = []
    @Published var state: AppState = .idle
    @Published var progress: CleanProgress = CleanProgress(completed: 0, total: 0, currentItem: "", bytesFreed: 0)
    @Published var selectedCategory: CleanCategory? = nil

    // ── Storage tab state ─────────────────────────────────────────────────
    @Published var categories: [StorageCategory] = []
    @Published var apfsVolumes: [APFSVolume] = []
    @Published var isStorageScanning: Bool = false

    // ── Shared disk info ──────────────────────────────────────────────────
    @Published var diskTotal: Int64 = 0
    @Published var diskFree:  Int64 = 0

    // Convenience used by StorageView
    var isScanning: Bool { isStorageScanning }

    // ── Init ──────────────────────────────────────────────────────────────

    init() {
        refreshDiskInfo()
    }

    // ── Cleaner computed properties ───────────────────────────────────────

    var selectedBytes: Int64 {
        items.filter { $0.isSelected && $0.exists }.reduce(0) { $0 + $1.sizeBytes }
    }

    var totalFoundBytes: Int64 {
        items.filter(\.exists).reduce(0) { $0 + $1.sizeBytes }
    }

    var hasPermissionDeniedItems: Bool {
        items.contains(where: { $0.exists && $0.permissionDenied })
    }

    var itemsByCategory: [CleanCategory: [CleanableItem]] {
        Dictionary(grouping: items, by: \.category)
    }

    var categoriesWithData: [CleanCategory] {
        CleanCategory.allCases.filter { cat in
            itemsByCategory[cat]?.contains(where: \.exists) == true
        }
    }

    var diskUsed: Int64 { diskTotal - diskFree }
    var diskUsedFraction: Double {
        guard diskTotal > 0 else { return 0 }
        return Double(diskUsed) / Double(diskTotal)
    }

    // ── Unified scan ──────────────────────────────────────────────────────

    /// Launches a full scan: cleanable items + storage breakdown, in parallel.
    func scan() {
        state = .scanning
        isStorageScanning = true
        items = []
        categories = Self.storageSkeleton()

        Task {
            // Run cleaner scan + storage size computation + APFS volumes concurrently
            async let cleanerResult  = runCleanerScan()
            async let storageResult  = Self.computeStorageCategories()
            async let apfsResult     = CleanerService.shared.scanAPFSVolumes()
            let (cleanItems, storeCats, volumes) = await (cleanerResult, storageResult, apfsResult)

            refreshDiskInfo()

            items        = cleanItems
            categories   = Self.normalizedStorage(storeCats,
                                                  diskTotal: diskTotal,
                                                  diskFree:  diskFree)
            apfsVolumes  = volumes
            state            = .ready
            isStorageScanning = false
        }
    }

    // ── Storage-only rescan ───────────────────────────────────────────────

    /// Used by the Storage tab refresh button — re-scans everything (keeps
    /// both tabs in sync) but updates the disk info first.
    func rescanStorage() {
        scan()
    }

    // ── Clean action ──────────────────────────────────────────────────────

    func clean() {
        guard case .ready = state else { return }
        state = .cleaning

        Task {
            let result = await CleanerService.shared.clean(
                items: items,
                progress: { [weak self] p in
                    Task { @MainActor [weak self] in self?.progress = p }
                }
            )

            refreshDiskInfo()
            let updated = await CleanerService.shared.scan(items: items)
            items = updated

            state = .done(bytesFreed: result.bytesFreed, skipped: result.skippedItems)
        }
    }

    func resetToReady() {
        guard case .done(_, _) = state else { return }
        state = .ready
    }

    // ── Selection helpers ─────────────────────────────────────────────────

    func toggleSelection(itemID: UUID) {
        guard let idx = items.firstIndex(where: { $0.id == itemID }) else { return }
        guard !items[idx].permissionDenied else { return }
        items[idx].isSelected.toggle()
    }

    func selectAll(in category: CleanCategory, value: Bool) {
        for idx in items.indices
        where items[idx].category == category && !items[idx].permissionDenied {
            items[idx].isSelected = value
        }
    }

    func selectAllCategories(value: Bool) {
        for idx in items.indices where !items[idx].permissionDenied {
            items[idx].isSelected = value
        }
    }

    func categoryBytes(_ category: CleanCategory) -> Int64 {
        itemsByCategory[category]?.filter(\.exists).reduce(0) { $0 + $1.sizeBytes } ?? 0
    }

    func categorySelectedBytes(_ category: CleanCategory) -> Int64 {
        itemsByCategory[category]?
            .filter { $0.isSelected && $0.exists }
            .reduce(0) { $0 + $1.sizeBytes } ?? 0
    }

    func isAllSelected(_ category: CleanCategory) -> Bool {
        itemsByCategory[category]?.filter(\.exists).allSatisfy(\.isSelected) == true
    }

    // ── Private: cleaner scan ─────────────────────────────────────────────

    private func runCleanerScan() async -> [CleanableItem] {
        let catalog  = CleanerService.shared.makeCatalog()
        let scanned  = await CleanerService.shared.scan(items: catalog)

        async let largeDownloads = CleanerService.shared.scanLargeDownloads()
        async let unusedApps     = CleanerService.shared.scanUnusedApps(olderThanMonths: 6)
        async let orphanedData   = CleanerService.shared.scanOrphanedAppData()
        async let gitTmpPacks    = CleanerService.shared.scanGitTmpPacks()
        let (downloads, apps, orphaned, tmpPacks) = await (largeDownloads, unusedApps, orphanedData, gitTmpPacks)

        return scanned + downloads + apps + orphaned + tmpPacks
    }

    // ── Private: disk info ────────────────────────────────────────────────

    private func refreshDiskInfo() {
        if let values = try? URL(fileURLWithPath: "/").resourceValues(
            forKeys: [.volumeTotalCapacityKey, .volumeAvailableCapacityKey]
        ) {
            diskTotal = Int64(values.volumeTotalCapacity ?? 0)
            diskFree  = Int64(values.volumeAvailableCapacity ?? 0)
        }
    }

    // ── Private: storage categories (lifted from StorageViewModel) ────────

    private static func storageSkeleton() -> [StorageCategory] {
        storageDefinition().map {
            StorageCategory(id: $0.id, icon: $0.icon, color: $0.color,
                            bytes: 0, isCalculating: true, paths: $0.paths)
        }
    }

    private static func computeStorageCategories() async -> [StorageCategory] {
        let defs = storageDefinition()
        return await withTaskGroup(of: StorageCategory.self) { group in
            for def in defs {
                group.addTask {
                    let bytes = def.paths.reduce(Int64(0)) { acc, path in
                        acc + directorySize(at: path)
                    }
                    return StorageCategory(id: def.id, icon: def.icon, color: def.color,
                                          bytes: bytes, isCalculating: false, paths: def.paths)
                }
            }
            var results: [StorageCategory] = []
            for await cat in group { results.append(cat) }
            return defs.map { def in
                results.first(where: { $0.id == def.id }) ??
                    StorageCategory(id: def.id, icon: def.icon, color: def.color, bytes: 0)
            }
        }
    }

    private static func normalizedStorage(_ cats: [StorageCategory],
                                          diskTotal: Int64,
                                          diskFree: Int64) -> [StorageCategory] {
        let knownBytes = cats.reduce(Int64(0)) { $0 + $1.bytes }
        let diskUsed   = diskTotal - diskFree
        let otherBytes = max(0, diskUsed - knownBytes)

        var result = cats.map { cat -> StorageCategory in
            var c = cat
            c.fraction = diskTotal > 0 ? Double(c.bytes) / Double(diskTotal) : 0
            return c
        }

        let otherFraction = diskTotal > 0 ? Double(otherBytes) / Double(diskTotal) : 0
        result.append(StorageCategory(
            id: .storOther, icon: "externaldrive.fill", color: .gray,
            bytes: otherBytes, isCalculating: false, fraction: otherFraction
        ))

        let freeFraction = diskTotal > 0 ? Double(diskFree) / Double(diskTotal) : 0
        result.append(StorageCategory(
            id: .storFree, icon: "minus.circle",
            color: Color(.separatorColor).opacity(0.5),
            bytes: diskFree, isCalculating: false, fraction: freeFraction
        ))

        return result
    }

    private static func storageDefinition() -> [(id: LKey, icon: String, color: Color, paths: [String])] {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        return [
            (id: .storApps,
             icon: "square.grid.2x2.fill",
             color: .blue,
             paths: ["/Applications", "\(home)/Applications"]),

            (id: .storAppData,
             icon: "sdcard.fill",
             color: Color(red: 0.2, green: 0.6, blue: 0.9),
             paths: [
                "\(home)/Library/Application Support",
                "\(home)/Library/Containers",
                "\(home)/Library/Group Containers",
                "\(home)/Library/Mobile Documents",
                "\(home)/.ollama",
                "\(home)/.lmstudio",
                "/Library/Application Support",
             ]),

            (id: .storDeveloper,
             icon: "hammer.fill",
             color: .indigo,
             paths: [
                "\(home)/Library/Developer",
                "\(home)/Library/Caches/com.apple.dt.Xcode",
                "\(home)/Library/Caches/org.llvm.clang",
                "\(home)/Library/Python",
                "\(home)/.nvm",
                "\(home)/.pyenv",
                "\(home)/.rbenv",
                "\(home)/.rvm",
                "\(home)/.gradle",
                "\(home)/.android",
                "\(home)/.cargo",
                "\(home)/.pub-cache",
                "/Library/Developer",
             ]),

            (id: .storDocuments,
             icon: "doc.fill",
             color: .yellow,
             paths: ["\(home)/Documents", "\(home)/Desktop", "\(home)/Downloads"]),

            (id: .storPhotosVideos,
             icon: "photo.fill",
             color: .orange,
             paths: ["\(home)/Pictures"]),

            (id: .storMusic,
             icon: "music.note",
             color: .pink,
             paths: ["\(home)/Music"]),

            (id: .storMovies,
             icon: "film.fill",
             color: .purple,
             paths: ["\(home)/Movies"]),

            (id: .storCaches,
             icon: "memorychip",
             color: Color(red: 0.5, green: 0.7, blue: 1.0),
             paths: [
                "\(home)/Library/Caches",
                "\(home)/Library/HTTPStorages",
                "/Library/Caches",
                "/private/var/folders",
                "/private/var/vm",
             ]),

            (id: .storLogs,
             icon: "doc.text.fill",
             color: .brown,
             paths: [
                "\(home)/Library/Logs",
                "/Library/Logs",
                "/var/log",
                "/private/var/log",
                "/private/var/db/diagnostics",
                "/private/var/db/uuidtext",
             ]),

            (id: .storiOSBackups,
             icon: "icloud.fill",
             color: .cyan,
             paths: ["\(home)/Library/Application Support/MobileSync/Backup"]),

            (id: .storTrash,
             icon: "trash.fill",
             color: .red,
             paths: ["\(home)/.Trash", "/.Trashes"]),

            (id: .storSystem,
             icon: "gearshape.2.fill",
             color: Color(red: 0.55, green: 0.55, blue: 0.6),
             paths: [
                "/private/var/db",
                "/private/var/protected",
                "/private/var/mobile",
                "/Library/Caches/com.apple.iconservices.store",
                "/System/Library/dyld",
             ]),
        ]
    }

    nonisolated private static func directorySize(at path: String) -> Int64 {
        let fm = FileManager.default
        guard fm.fileExists(atPath: path) else { return 0 }
        guard let enumerator = fm.enumerator(
            at: URL(fileURLWithPath: path),
            includingPropertiesForKeys: [.totalFileAllocatedSizeKey, .fileAllocatedSizeKey],
            options: [],
            errorHandler: { _, _ in false }
        ) else { return 0 }

        var total: Int64 = 0
        for case let url as URL in enumerator {
            if let rv = try? url.resourceValues(
                forKeys: [.totalFileAllocatedSizeKey, .fileAllocatedSizeKey]
            ) {
                total += Int64(rv.totalFileAllocatedSize ?? rv.fileAllocatedSize ?? 0)
            }
        }
        return total
    }
}
