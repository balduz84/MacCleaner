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
    /// What the Data volume holds, largest first.
    @Published var categories: [StorageCategory] = []
    /// Volumes of the startup container (System, Data, Preboot, VM…).
    @Published var apfsVolumes: [APFSVolume] = []
    @Published var isStorageScanning: Bool = false
    /// Space the Data volume uses, and how much of it the walk could read.
    @Published var dataVolumeBytes: Int64 = 0
    @Published var measuredBytes: Int64 = 0
    private var storageTask: Task<Void, Never>?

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

    /// Items shown in the lists: present on disk and not empty.
    var listedItems: [CleanableItem] {
        items.filter(\.isListed)
    }

    func listedItems(in category: CleanCategory?) -> [CleanableItem] {
        guard let category else { return listedItems }
        return items.filter { $0.category == category && $0.isListed }
    }

    /// What the Clean button acts on.
    var selectedItems: [CleanableItem] {
        items.filter { $0.isSelected && $0.isListed && !$0.permissionDenied }
    }

    var selectedBytes: Int64 {
        selectedItems.deduplicatedBytes
    }

    var totalFoundBytes: Int64 {
        listedItems.deduplicatedBytes
    }

    var hasPermissionDeniedItems: Bool {
        items.contains(where: { $0.exists && $0.permissionDenied })
    }

    /// The Trash is emptied permanently even when deletions go to the Trash.
    var selectionIncludesTrash: Bool {
        selectedItems.contains { SafetyGuard.shared.isInTrash($0.path) }
    }

    /// Selected items marked "review before deleting".
    var selectedReviewCount: Int {
        selectedItems.filter { !$0.isSafe }.count
    }

    var itemsByCategory: [CleanCategory: [CleanableItem]] {
        Dictionary(grouping: items, by: \.category)
    }

    var categoriesWithData: [CleanCategory] {
        CleanCategory.allCases.filter { cat in
            itemsByCategory[cat]?.contains(where: \.isListed) == true
        }
    }

    var diskUsed: Int64 { diskTotal - diskFree }
    var diskUsedFraction: Double {
        guard diskTotal > 0 else { return 0 }
        return Double(diskUsed) / Double(diskTotal)
    }

    // ── Unified scan ──────────────────────────────────────────────────────

    /// Launches a full scan: cleanable items + storage breakdown, in parallel.
    /// The two finish independently: the storage walk reads the whole disk
    /// and must not hold back the list of things to clean.
    func scan() {
        state = .scanning
        items = []
        scanStorage()

        let options = AppSettings.shared.snapshot()

        Task {
            let cleanItems = await runCleanerScan(options: options)
            refreshDiskInfo()
            items = cleanItems
            state = .ready
        }
    }

    // ── Storage ───────────────────────────────────────────────────────────

    /// macOS's own volumes: everything in the startup container but Data.
    var macOSVolumes: [APFSVolume] {
        apfsVolumes.filter { $0.role != .data }
    }

    var macOSBytes: Int64 {
        macOSVolumes.reduce(0) { $0 + $1.bytes }
    }

    /// Space on the Data volume the walk could not read: other apps' protected
    /// data, the Photos library, root-only system folders.
    var unreadableBytes: Int64 {
        isStorageScanning ? 0 : max(0, dataVolumeBytes - measuredBytes)
    }

    /// Used by the Storage tab refresh button.
    func rescanStorage() {
        refreshDiskInfo()
        scanStorage()
    }

    /// Walks the Data volume once and splits it into categories, publishing
    /// the totals as they grow.
    func scanStorage() {
        storageTask?.cancel()
        isStorageScanning = true
        measuredBytes = 0
        categories = []

        storageTask = Task {
            let volumes = await CleanerService.shared.scanAPFSVolumes()
            apfsVolumes = volumes
            dataVolumeBytes = volumes.first(where: { $0.role == .data })?.bytes
                ?? DataVolume.usedBytes() ?? 0

            let plan = await Task.detached(priority: .utility) { StorageAnalyzer.plan() }.value
            let clones = CloneRegistry()
            var totals: [LKey: Int64] = [:]
            var lastPublished = Date.distantPast

            await withTaskGroup(of: [LKey: Int64].self) { group in
                // A few units at a time, at low priority: the clean-up scan
                // runs alongside and is what the user is waiting for.
                var pending = plan.units[...]
                let width = max(2, ProcessInfo.processInfo.activeProcessorCount / 2)
                for _ in 0..<width {
                    guard let unit = pending.popFirst() else { break }
                    group.addTask(priority: .utility) { StorageAnalyzer.measure(unit, plan: plan, clones: clones) }
                }
                for await partial in group {
                    if Task.isCancelled {
                        group.cancelAll()
                        return
                    }
                    for (key, bytes) in partial { totals[key, default: 0] += bytes }
                    if let unit = pending.popFirst() {
                        group.addTask(priority: .utility) { StorageAnalyzer.measure(unit, plan: plan, clones: clones) }
                    }
                    if Date().timeIntervalSince(lastPublished) > 0.5 {
                        lastPublished = Date()
                        measuredBytes = totals.values.reduce(0, +)
                        categories = Self.storageCategories(totals, plan: plan)
                    }
                }
            }
            guard !Task.isCancelled else { return }

            measuredBytes = totals.values.reduce(0, +)
            categories = Self.storageCategories(totals, plan: plan)
            refreshDiskInfo()
            isStorageScanning = false
        }
    }

    // ── Clean action ──────────────────────────────────────────────────────

    func clean() {
        guard case .ready = state else { return }
        let toClean = selectedItems
        guard !toClean.isEmpty else { return }
        state = .cleaning
        refreshDiskInfo()
        let freeBefore = diskFree

        Task {
            var result = await CleanerService.shared.clean(
                items: toClean,
                progress: { [weak self] p in
                    Task { @MainActor [weak self] in self?.progress = p }
                }
            )

            let updated = await CleanerService.shared.scan(items: items)
            items = updated

            // Measured after the rescan: APFS releases the blocks of large
            // deletions asynchronously, a few seconds later.
            refreshDiskInfo()
            result.diskFreeBefore = freeBefore
            result.diskFreeAfter = diskFree
            state = .done(result)
        }
    }

    func resetToReady() {
        guard case .done = state else { return }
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

    /// Checks every item of `category` (or of the whole list when `nil`),
    /// or unchecks them all when they already are.
    func toggleSelection(in category: CleanCategory?) {
        let value = selectionState(in: category) != .all
        if let category {
            selectAll(in: category, value: value)
        } else {
            selectAllCategories(value: value)
        }
    }

    func selectionState(in category: CleanCategory?) -> SelectionState {
        let selectable = listedItems(in: category).filter { !$0.permissionDenied }
        let selected = selectable.filter(\.isSelected).count
        if selected == 0 { return .none }
        return selected == selectable.count ? .all : .some
    }

    /// Adds the item's path to the exclusions in Settings and drops it from
    /// the list, so it is neither cleaned now nor found again.
    func exclude(itemID: UUID) {
        guard let item = items.first(where: { $0.id == itemID }) else { return }
        AppSettings.shared.addExclusion(item.path)
        items.removeAll { $0.id == itemID }
    }

    /// Only unreadable items: the sidebar shows a lock instead of "Zero KB".
    func isLocked(_ category: CleanCategory) -> Bool {
        let listed = listedItems(in: category)
        return !listed.isEmpty && listed.allSatisfy(\.permissionDenied)
    }

    func categoryBytes(_ category: CleanCategory) -> Int64 {
        listedItems(in: category).deduplicatedBytes
    }

    func categorySelectedBytes(_ category: CleanCategory) -> Int64 {
        listedItems(in: category).filter(\.isSelected).deduplicatedBytes
    }

    // ── Private: cleaner scan ─────────────────────────────────────────────

    private func runCleanerScan(options: ScanOptions) async -> [CleanableItem] {
        let service = CleanerService.shared
        async let catalog = service.scan(items: service.makeCatalog())
        async let dynamic = ScanCoordinator.runDynamicScanners(options: options)
        let items = await catalog + (await dynamic)

        // Nothing protected ever reaches the UI.
        return SafetyGuard.shared.filter(items)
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

    // ── Private: storage categories ───────────────────────────────────────

    private static let storageStyle: [LKey: (icon: String, color: Color)] = [
        .storApps:          ("square.grid.2x2.fill", .blue),
        .storDocuments:     ("doc.fill", .yellow),
        .storDeveloper:     ("hammer.fill", .indigo),
        .storAppData:       ("sdcard.fill", Color(red: 0.2, green: 0.6, blue: 0.9)),
        .storCloud:         ("icloud.fill", .cyan),
        .storPhotosVideos:  ("photo.fill", .orange),
        .storMusic:         ("music.note", .pink),
        .storMovies:        ("film.fill", .purple),
        .storCaches:        ("memorychip", .teal),
        .storLogs:          ("doc.text.fill", .brown),
        .storiOSBackups:    ("iphone", .mint),
        .storTrash:         ("trash.fill", .red),
        .storSystem:        ("gearshape.2.fill", Color(red: 0.55, green: 0.55, blue: 0.6)),
        .storPendingUpdate: ("arrow.down.circle.fill", .green),
        .storHomeOther:     ("house.fill", Color(red: 0.62, green: 0.5, blue: 0.4)),
    ]

    private static func storageCategories(_ totals: [LKey: Int64],
                                          plan: StorageAnalyzer.Plan) -> [StorageCategory] {
        totals
            .filter { $0.value > 0 }
            .map { key, bytes in
                let style = storageStyle[key] ?? ("folder.fill", .gray)
                return StorageCategory(id: key, icon: style.icon, color: style.color, bytes: bytes,
                                       paths: plan.pathsByCategory[key] ?? [])
            }
            .sorted { $0.bytes > $1.bytes }
    }
}
