import Foundation
import SwiftUI

@MainActor
final class SystemViewModel: ObservableObject {

    // ── Monitor ───────────────────────────────────────────────────────────
    @Published var stats = SystemStats()
    @Published var processes: [ProcessItem] = []
    @Published var showAppsOnly = false

    // ── Start-up items ────────────────────────────────────────────────────
    @Published var launchItems: [LaunchItem] = []
    @Published var isLoadingLaunchItems = false

    // ── Maintenance ───────────────────────────────────────────────────────
    @Published var runningTask: MaintenanceTask?
    @Published var outcomes: [MaintenanceOutcome] = []

    private var timer: Task<Void, Never>?

    var visibleProcesses: [ProcessItem] {
        showAppsOnly ? processes.filter(\.isApplication) : processes
    }

    deinit { timer?.cancel() }

    // MARK: - Live refresh

    /// Refreshes every 2 s while the System tab is on screen. The first CPU
    /// reading is always 0 because usage is a delta between two samples, so an
    /// initial sample is taken immediately and discarded by the next one.
    func startMonitoring() {
        guard timer == nil else { return }
        timer = Task { [weak self] in
            while !Task.isCancelled {
                await self?.refresh()
                try? await Task.sleep(nanoseconds: 2_000_000_000)
            }
        }
    }

    func stopMonitoring() {
        timer?.cancel()
        timer = nil
    }

    private func refresh() async {
        let snapshot = SystemMonitorService.shared.snapshot()
        let procs = await SystemMonitorService.shared.topProcesses()
        stats = snapshot
        processes = procs
    }

    // MARK: - Processes

    func quit(_ process: ProcessItem) {
        _ = SystemMonitorService.shared.quit(pid: process.id)
        processes.removeAll { $0.id == process.id }
    }

    func forceQuit(_ process: ProcessItem) {
        _ = SystemMonitorService.shared.forceQuit(pid: process.id)
        processes.removeAll { $0.id == process.id }
    }

    // MARK: - Start-up items

    func loadLaunchItems() {
        guard !isLoadingLaunchItems else { return }
        isLoadingLaunchItems = true
        Task {
            launchItems = await MaintenanceService.shared.scanLaunchItems()
            isLoadingLaunchItems = false
        }
    }

    func toggle(_ item: LaunchItem) {
        guard MaintenanceService.shared.toggle(item) else { return }
        loadLaunchItems()
    }

    func remove(_ item: LaunchItem) {
        guard MaintenanceService.shared.remove(item) else { return }
        loadLaunchItems()
    }

    // MARK: - Maintenance

    func run(_ task: MaintenanceTask) {
        guard runningTask == nil else { return }
        runningTask = task
        Task {
            let outcome = await MaintenanceService.shared.run(task)
            outcomes.insert(outcome, at: 0)
            if outcomes.count > 8 { outcomes.removeLast(outcomes.count - 8) }
            runningTask = nil
            if task == .thinLocalSnapshots || task == .emptyTrash || task == .freeMemory {
                await refresh()
            }
        }
    }
}
