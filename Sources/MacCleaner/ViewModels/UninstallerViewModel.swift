import Foundation
import SwiftUI

@MainActor
final class UninstallerViewModel: ObservableObject {

    @Published var apps: [InstalledApp] = []
    @Published var residuals: [ResidualFile] = []
    @Published var selectedApp: InstalledApp?
    @Published var searchText: String = ""

    @Published var isScanningApps = false
    @Published var isScanningResiduals = false
    @Published var lastResult: UninstallResult?

    /// Bumped on every app selection so a late residual scan cannot overwrite
    /// the results of a newer one.
    private var residualToken = UUID()

    var filteredApps: [InstalledApp] {
        guard !searchText.isEmpty else { return apps }
        let query = searchText.lowercased()
        return apps.filter {
            $0.name.lowercased().contains(query)
                || ($0.bundleID?.lowercased().contains(query) ?? false)
        }
    }

    var totalAppBytes: Int64 { apps.reduce(0) { $0 + $1.sizeBytes } }

    var selectedResidualBytes: Int64 {
        residuals.filter(\.isSelected).reduce(0) { $0 + $1.sizeBytes }
    }

    var selectedResidualCount: Int {
        residuals.filter(\.isSelected).count
    }

    /// Residual rows grouped by kind, in the enum's declaration order.
    var residualsByKind: [(kind: ResidualKind, files: [ResidualFile])] {
        let grouped = Dictionary(grouping: residuals, by: \.kind)
        return ResidualKind.allCases.compactMap { kind in
            guard let files = grouped[kind], !files.isEmpty else { return nil }
            return (kind, files.sorted { $0.sizeBytes > $1.sizeBytes })
        }
    }

    // MARK: - Scanning

    func loadApps() {
        guard !isScanningApps else { return }
        isScanningApps = true
        lastResult = nil

        Task {
            let found = await AppUninstallService.shared.scanInstalledApps()
            apps = found
            isScanningApps = false
            // Keep the current selection alive across a refresh.
            if let current = selectedApp, !found.contains(current) {
                selectedApp = nil
                residuals = []
            }
        }
    }

    func select(_ app: InstalledApp) {
        selectedApp = app
        residuals = []
        lastResult = nil
        isScanningResiduals = true

        let token = UUID()
        residualToken = token

        Task {
            let found = await AppUninstallService.shared.scanResiduals(for: app)
            guard residualToken == token else { return }
            residuals = found
            isScanningResiduals = false
        }
    }

    // MARK: - Selection

    func toggle(_ file: ResidualFile) {
        guard let index = residuals.firstIndex(where: { $0.path == file.path }) else { return }
        residuals[index].isSelected.toggle()
    }

    func setAll(_ value: Bool) {
        for index in residuals.indices { residuals[index].isSelected = value }
    }

    /// Deselects the `.app` bundle so only the leftovers are removed.
    func keepApplication() {
        guard let index = residuals.firstIndex(where: { $0.kind == .application }) else { return }
        residuals[index].isSelected = false
    }

    var isApplicationSelected: Bool {
        residuals.first(where: { $0.kind == .application })?.isSelected ?? false
    }

    // MARK: - Uninstall

    func uninstall() {
        guard let app = selectedApp, selectedResidualCount > 0 else { return }
        let toRemove = residuals

        Task {
            let result = await AppUninstallService.shared.uninstall(app: app, residuals: toRemove)
            lastResult = result
            // The app itself may be gone now: refresh both lists.
            loadApps()
            if result.removed > 0 {
                let survivors = await AppUninstallService.shared.scanResiduals(for: app)
                residuals = survivors.filter { FileManager.default.fileExists(atPath: $0.path) }
            }
        }
    }
}
