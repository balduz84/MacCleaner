import Foundation

// MARK: - DiskTreeService
// @MainActor: FolderNode è @MainActor, quindi il servizio lo è di conseguenza.
// Le operazioni pesanti su filesystem vengono delegate a Task.detached.

@MainActor
final class DiskTreeService {
    static let shared = DiskTreeService()
    private init() {}

    // MARK: - Top-level roots

    /// The home folder, then every top-level folder of the Data volume.
    /// The old fixed list (home, /Applications, /Library) left out Homebrew in
    /// /opt, the system assets, /private and a downloaded macOS update: tens
    /// of GB the tree could not explain.
    func makeRoots() -> [FolderNode] {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        return [FolderNode(name: "Home (~)", path: home, depth: 0)]
            + DataVolume.topLevelFolders().map { FolderNode(name: $0.name, path: $0.path, depth: 0) }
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

            // One child per task: measuring them one after the other made the
            // home folder take minutes.
            return await withTaskGroup(of: Entry.self) { group in
                for name in names {
                    group.addTask {
                        let childPath = (path as NSString).appendingPathComponent(name)
                        var isDir: ObjCBool = false
                        FileManager.default.fileExists(atPath: childPath, isDirectory: &isDir)
                        let (size, denied) = DiskTreeService.computeSize(at: childPath)
                        return (name, childPath, size, denied, isDir.boolValue)
                    }
                }
                var result: [Entry] = []
                for await entry in group { result.append(entry) }
                // Ordina per dimensione decrescente
                return result.sorted { $0.size > $1.size }
            }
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
        // The children are the whole content: their sum is the folder size,
        // so roots need no separate walk.
        node.sizeBytes = total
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
            // File singolo: spazio occupato su disco, come per le cartelle.
            let rv = try? URL(fileURLWithPath: path).resourceValues(
                forKeys: [.totalFileAllocatedSizeKey, .fileAllocatedSizeKey])
            return (Int64(rv?.totalFileAllocatedSize ?? rv?.fileAllocatedSize ?? 0), false)
        }

        // Cartella — enumerate ricorsivo.
        // Una libreria Foto/Musica/TV viene segnata come non ispezionata
        // invece di essere attraversata: aprirla farebbe comparire la
        // richiesta di permessi di macOS a ogni scansione.
        if SafetyGuard.isPrivacyGated(path: path) { return (0, true) }
        // Cloud folders are listed through their provider, which can keep
        // the call waiting for minutes: they stay unmeasured.
        if SafetyGuard.isCloudFolder(path) { return (0, true) }

        // Hidden files count: skipping them hid ~/.nuget, ~/.vscode, every
        // repository's .git and similar folders worth tens of GB.
        let keys: [URLResourceKey] = [.totalFileAllocatedSizeKey, .fileAllocatedSizeKey, .isVolumeKey]
        var size: Int64 = 0
        var denied = false
        guard let enumerator = fm.enumerator(
            at: URL(fileURLWithPath: path),
            includingPropertiesForKeys: keys,
            options: [],
            errorHandler: { _, error in
                let code = (error as NSError).code
                if code == NSFileReadNoPermissionError { denied = true }
                // Prosegue con il resto dell'albero: fermarsi al primo errore
                // troncava la dimensione di tutta la cartella.
                return true
            }
        ) else { return (0, true) }

        for case let url as URL in enumerator {
            if SafetyGuard.isPrivacyGated(url) || SafetyGuard.cloudFolders.contains(url.path) {
                enumerator.skipDescendants()
                continue
            }
            guard let rv = try? url.resourceValues(forKeys: Set(keys)) else { continue }
            // Another volume mounted inside the tree (simulator runtimes in
            // /Library/Developer) is not space used on this one.
            if rv.isVolume == true {
                enumerator.skipDescendants()
                continue
            }
            size += Int64(rv.totalFileAllocatedSize ?? rv.fileAllocatedSize ?? 0)
        }
        return (size, denied)
    }
}
