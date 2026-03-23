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
            // Calcola dimensioni root in parallelo con du -sk
            await DiskTreeService.shared.loadRootSizes(roots)

            // Poi carica il primo livello di figli per ogni root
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
            await DiskTreeService.shared.loadRootSizes(nodes)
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
    func deleteNode(_ node: FolderNode, from parent: FolderNode?) async -> String? {
        do {
            try FileManager.default.removeItem(atPath: node.path)
        } catch {
            return error.localizedDescription
        }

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
