import Foundation
import SwiftUI

// MARK: - SpaceTreeViewModel

@MainActor
final class SpaceTreeViewModel: ObservableObject {
    @Published var roots: [FolderNode] = []
    @Published var isScanning: Bool = false
    @Published var scanProgress: String = ""

    private var scanTask: Task<Void, Never>?

    // MARK: - Load roots

    func loadRoots() {
        scanTask?.cancel()
        roots = DiskTreeService.shared.makeRoots()
        isScanning = true
        scanProgress = "Calculating sizes…"

        scanTask = Task {
            // Il primo livello di figli dà anche la dimensione di ogni root.
            await withTaskGroup(of: Void.self) { group in
                for root in roots {
                    group.addTask {
                        await MainActor.run {
                            self.scanProgress = "Scanning \(root.name)…"
                        }
                        await DiskTreeService.shared.loadChildren(of: root)
                    }
                }
            }

            guard !Task.isCancelled else { return }
            roots.sort { $0.sizeBytes > $1.sizeBytes }
            isScanning   = false
            scanProgress = ""
        }
    }

    func cancelScan() {
        scanTask?.cancel()
        scanTask     = nil
        isScanning   = false
        scanProgress = ""
    }

    // MARK: - Load specific paths (called from StorageView category tap)

    func loadPaths(_ paths: [String], title: String) {
        scanTask?.cancel()
        // Build one root per path
        let nodes: [FolderNode] = paths.map { path in
            let name = URL(fileURLWithPath: path).lastPathComponent
            return FolderNode(name: name.isEmpty ? path : name, path: path, depth: 0)
        }
        roots = nodes
        isScanning = true
        scanProgress = title

        scanTask = Task {
            await withTaskGroup(of: Void.self) { group in
                for node in nodes {
                    group.addTask {
                        await MainActor.run { self.scanProgress = node.name }
                        await DiskTreeService.shared.loadChildren(of: node)
                    }
                }
            }
            guard !Task.isCancelled else { return }
            isScanning   = false
            scanProgress = ""
        }
    }

    // MARK: - Toggle expand

    func toggle(_ node: FolderNode) {
        if node.isExpanded {
            node.isExpanded = false
        } else {
            node.isExpanded = true
            if !node.isLoaded {
                Task { await DiskTreeService.shared.loadChildren(of: node) }
            }
        }
    }

    // MARK: - Delete node

    /// Elimina la cartella dal disco e la rimuove dall'albero in memoria.
    /// Ritorna nil se ok, altrimenti il messaggio di errore.
    ///
    /// Passa da `SafetyGuard` e rispetta l'impostazione "sposta nel Cestino"
    /// come la pulizia: prima questo pulsante cancellava definitivamente
    /// qualunque cartella, anche Documenti o Applicazioni.
    func deleteNode(_ node: FolderNode, from parent: FolderNode?) async -> String? {
        let safety = SafetyGuard.shared
        if let reason = safety.blockReason(for: node.path) {
            return reason
        }
        let useTrash = UserDefaults.standard.bool(forKey: AppSettings.Key.moveToTrash)
            && !safety.isInTrash(node.path)
        do {
            try CleanerService.shared.remove(path: node.path, useTrash: useTrash)
        } catch {
            return error.localizedDescription
        }
        DeletionLogService.shared.append(DeletionRecord(
            date: Date(), path: node.path, displayName: node.name, source: "diskAnalysis",
            bytes: node.sizeBytes, movedToTrash: useTrash, succeeded: true))

        // Rimuovi dall'albero e aggiorna la dimensione del padre
        let sizeFreed = node.sizeBytes
        if let parent {
            parent.children.removeAll { $0.id == node.id }
            if parent.sizeBytes >= sizeFreed { parent.sizeBytes -= sizeFreed }
            // Ricalcola frazioni fratelli
            let total = parent.children.reduce(0) { $0 + $1.sizeBytes }
            for child in parent.children {
                child.fractionOfParent = total > 0 ? Double(child.sizeBytes) / Double(total) : 0
            }
        } else {
            roots.removeAll { $0.id == node.id }
        }
        return nil
    }
}
