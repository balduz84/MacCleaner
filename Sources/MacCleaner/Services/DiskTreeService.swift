import Foundation

// MARK: - DiskTreeService
// @MainActor: FolderNode è @MainActor, quindi il servizio lo è di conseguenza.
// Le operazioni pesanti su filesystem vengono delegate a Task.detached.

@MainActor
final class DiskTreeService {
    static let shared = DiskTreeService()
    private init() {}

    // MARK: - Top-level roots

    /// Nodi radice: Home, Applications, Library di sistema
    func makeRoots() -> [FolderNode] {
        let home = FileManager.default.homeDirectoryForCurrentUser
        let defs: [(String, String)] = [
            ("Home (~)",       home.path),
            ("Applications",   "/Applications"),
            ("System Library", "/Library"),
        ]
        return defs.map { FolderNode(name: $0.0, path: $0.1, depth: 0) }
    }

    // MARK: - Sizes

    /// Calcola le dimensioni di più nodi radice in parallelo.
    func loadRootSizes(_ nodes: [FolderNode]) async {
        await withTaskGroup(of: Void.self) { group in
            for node in nodes {
                group.addTask { await self.refreshSize(of: node) }
            }
        }
    }

    /// Calcola la dimensione di un singolo nodo (con IO in background).
    func refreshSize(of node: FolderNode) async {
        let path = node.path
        let (size, denied): (Int64, Bool) = await Task.detached(priority: .utility) {
            DiskTreeService.computeSize(at: path)
        }.value
        node.sizeBytes      = size
        node.permissionDenied = denied
    }

    // MARK: - Load children

    /// Carica il primo livello di figli di un nodo, calcolando le dimensioni.
    func loadChildren(of node: FolderNode) async {
        guard !node.isLoaded else { return }
        node.isLoading = true

        let path      = node.path
        let depth     = node.depth

        // 1) Leggi directory + dimensioni in background
        typealias Entry = (name: String, path: String, size: Int64, denied: Bool, isDir: Bool)
        let entries: [Entry] = await Task.detached(priority: .utility) {
            let fm = FileManager.default
            guard fm.isReadableFile(atPath: path),
                  let names = try? fm.contentsOfDirectory(atPath: path)
            else { return [] }

            var result: [Entry] = []
            for name in names {
                let childPath = (path as NSString).appendingPathComponent(name)
                var isDir: ObjCBool = false
                fm.fileExists(atPath: childPath, isDirectory: &isDir)
                let (size, denied) = DiskTreeService.computeSize(at: childPath)
                result.append((name, childPath, size, denied, isDir.boolValue))
            }
            // Ordina per dimensione decrescente
            return result.sorted { $0.size > $1.size }
        }.value

        // 2) Controlla se directory non leggibile
        if entries.isEmpty {
            let readable = FileManager.default.isReadableFile(atPath: path)
            if !readable { node.permissionDenied = true }
            node.isLoaded  = true
            node.isLoading = false
            return
        }

        // 3) Crea FolderNode (su @MainActor)
        let total = entries.reduce(0) { $0 + $1.size }
        var childNodes: [FolderNode] = []
        for entry in entries {
            let child = FolderNode(name: entry.name, path: entry.path, depth: depth + 1)
            child.sizeBytes        = entry.size
            child.permissionDenied = entry.denied
            child.isLoaded         = !entry.isDir || entry.denied  // foglia o accesso negato
            child.fractionOfParent = total > 0 ? Double(entry.size) / Double(total) : 0
            childNodes.append(child)
        }

        node.children  = childNodes
        node.isLoaded  = true
        node.isLoading = false
    }

    // MARK: - Static computation (nonisolated, runs on background threads)

    /// Calcola la dimensione ricorsiva di `path` senza actor isolation.
    nonisolated static func computeSize(at path: String) -> (Int64, Bool) {
        let fm = FileManager.default
        guard fm.isReadableFile(atPath: path) else { return (0, true) }

        var isDir: ObjCBool = false
        fm.fileExists(atPath: path, isDirectory: &isDir)

        if !isDir.boolValue {
            // File singolo
            if let attrs = try? fm.attributesOfItem(atPath: path),
               let bytes = attrs[.size] as? Int64 {
                return (bytes, false)
            }
            return (0, false)
        }

        // Cartella — enumerate ricorsivo
        var size: Int64 = 0
        var denied = false
        guard let enumerator = fm.enumerator(
            at: URL(fileURLWithPath: path),
            includingPropertiesForKeys: [.totalFileAllocatedSizeKey, .fileAllocatedSizeKey],
            options: [.skipsHiddenFiles],
            errorHandler: { _, error in
                let code = (error as NSError).code
                if code == NSFileReadNoPermissionError { denied = true }
                return false
            }
        ) else { return (0, true) }

        for case let url as URL in enumerator {
            if let rv = try? url.resourceValues(
                forKeys: [.totalFileAllocatedSizeKey, .fileAllocatedSizeKey]
            ) {
                size += Int64(rv.totalFileAllocatedSize ?? rv.fileAllocatedSize ?? 0)
            }
        }
        return (size, denied)
    }
}
