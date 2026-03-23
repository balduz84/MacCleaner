import Foundation

// MARK: - FolderNode

@MainActor
final class FolderNode: ObservableObject, Identifiable {
    let id = UUID()
    let name: String
    let path: String
    let depth: Int

    @Published var sizeBytes: Int64 = 0
    @Published var children: [FolderNode] = []
    @Published var isExpanded: Bool = false
    @Published var isLoading: Bool = false
    @Published var isLoaded: Bool = false
    @Published var permissionDenied: Bool = false

    var sizeFormatted: String {
        ByteCountFormatter.string(fromByteCount: sizeBytes, countStyle: .file)
    }

    /// Fraction relativa al nodo padre (impostata dopo il calcolo)
    var fractionOfParent: Double = 0.0

    init(name: String, path: String, depth: Int = 0) {
        self.name = name
        self.path = path
        self.depth = depth
    }
}
