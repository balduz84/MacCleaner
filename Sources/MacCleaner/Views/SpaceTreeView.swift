import SwiftUI

// MARK: - SpaceTreeView

struct SpaceTreeView: View {
    @EnvironmentObject var lm: LanguageManager
    @StateObject private var vm = SpaceTreeViewModel()

    /// When set, the view immediately scans these paths instead of the default roots.
    var initialPaths: [String]? = nil
    var initialTitle: String?   = nil

    // Stato per la conferma eliminazione
    @State private var nodeToDelete: FolderNode? = nil
    @State private var nodeToDeleteParent: FolderNode? = nil
    @State private var showDeleteAlert = false
    @State private var deleteErrorMessage: String? = nil
    @State private var showErrorAlert = false

    var body: some View {
        VStack(spacing: 0) {
            // ── Header ─────────────────────────────────────────────────────
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(lm[.treeTitle])
                        .font(.title2.bold())
                    Text(lm[.treeHint])
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if vm.isScanning {
                    HStack(spacing: 8) {
                        ProgressView()
                            .scaleEffect(0.7)
                        Text(vm.scanProgress)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Button(lm[.treeCancelBtn]) { vm.cancelScan() }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                    }
                } else {
                    Button {
                        vm.loadRoots()
                    } label: {
                        Label(lm[.btnScan], systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)

            Divider()

            // ── Legenda colori ─────────────────────────────────────────────
            HStack(spacing: 16) {
                Text(lm[.treeSizeLegend])
                    .font(.caption)
                    .foregroundStyle(.secondary)
                sizeKey(color: .red,    label: "> 1 GB")
                sizeKey(color: .orange, label: "> 100 MB")
                sizeKey(color: .yellow, label: "> 10 MB")
                sizeKey(color: .green,  label: "≤ 10 MB")
                Spacer()
                Text(lm[.treeAccessDenied])
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 6)
            .background(Color(.windowBackgroundColor).opacity(0.6))

            Divider()

            // ── Albero ─────────────────────────────────────────────────────
            if vm.roots.isEmpty && !vm.isScanning {
                Spacer()
                VStack(spacing: 16) {
                    Image(systemName: "chart.bar.doc.horizontal")
                        .font(.system(size: 48))
                        .foregroundStyle(.tertiary)
                    Text(lm[.treeNoData])
                        .foregroundStyle(.secondary)
                }
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 0, pinnedViews: []) {
                        ForEach(vm.roots) { root in
                            TreeNodeView(
                                node: root,
                                parent: nil,
                                vm: vm,
                                parentSize: root.sizeBytes,
                                onRequestDelete: requestDelete
                            )
                        }
                    }
                }
            }
        }
        // ── Alert conferma eliminazione ────────────────────────────────────
        .alert(lm[.treeDeleteConfirmTitle], isPresented: $showDeleteAlert, presenting: nodeToDelete) { node in
            Button(lm[.treeDeleteBtn], role: .destructive) {
                Task {
                    let err = await vm.deleteNode(node, from: nodeToDeleteParent)
                    if let err {
                        deleteErrorMessage = err
                        showErrorAlert = true
                    }
                    nodeToDelete = nil
                    nodeToDeleteParent = nil
                }
            }
            Button(lm[.treeCancelBtn], role: .cancel) {
                nodeToDelete = nil
                nodeToDeleteParent = nil
            }
        } message: { node in
            // Same rule as the clean-up: the Trash when the setting asks for it.
            if AppSettings.shared.moveToTrash {
                Text(String(format: lm[.treeTrashConfirmFmt], node.name, node.sizeFormatted)
                     + "\n" + lm[.confirmMsgTrash])
            } else {
                Text(String(format: lm[.treeDeleteConfirmFmt], node.name, node.sizeFormatted)
                     + "\n" + lm[.treeDeleteConfirmMsg])
            }
        }
        .alert(lm[.treeDeleteConfirmTitle], isPresented: $showErrorAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(deleteErrorMessage ?? "Unknown error")
        }
        .onAppear {
            if let paths = initialPaths, !paths.isEmpty {
                // Navigated here from StorageView — scan the requested paths
                vm.loadPaths(paths, title: initialTitle ?? "")
            }
        }
    }

    // Callback from TreeNodeView when user clicks trash button
    private func requestDelete(node: FolderNode, parent: FolderNode?) {
        nodeToDelete = node
        nodeToDeleteParent = parent
        showDeleteAlert = true
    }

    private func sizeKey(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color.opacity(0.85))
                .frame(width: 10, height: 10)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - TreeNodeView

struct TreeNodeView: View {
    @EnvironmentObject var lm: LanguageManager
    @ObservedObject var node: FolderNode
    let parent: FolderNode?
    @ObservedObject var vm: SpaceTreeViewModel
    let parentSize: Int64
    let onRequestDelete: (FolderNode, FolderNode?) -> Void

    @State private var isHovered = false

    private static let maxDepth = 8
    private let indentUnit: CGFloat = 18

    var body: some View {
        VStack(spacing: 0) {
            // ── Riga del nodo ──────────────────────────────────────────────
            HStack(spacing: 0) {
                // Indentazione
                Spacer()
                    .frame(width: CGFloat(node.depth) * indentUnit + 10)

                // Freccia expand/collapse
                expandButton

                // Icona
                Image(systemName: nodeIcon)
                    .foregroundStyle(nodeColor.opacity(0.85))
                    .font(.system(size: 14))
                    .frame(width: 20)

                // Nome
                Text(node.name)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .foregroundStyle(node.permissionDenied ? .secondary : .primary)

                if node.permissionDenied {
                    Image(systemName: "lock.fill")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                        .padding(.leading, 4)
                }

                Spacer()

                // ── Pulsante elimina (visibile al hover) ───────────────────
                if isHovered && !node.permissionDenied {
                    Button {
                        onRequestDelete(node, parent)
                    } label: {
                        Image(systemName: "trash")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                    .buttonStyle(.plain)
                    .help(String(format: lm[.treeDeletedFmt], node.name))
                    .padding(.trailing, 4)
                }

                // Barra relativa al padre
                if parentSize > 0 && node.sizeBytes > 0 {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color(.separatorColor).opacity(0.25))
                            RoundedRectangle(cornerRadius: 2)
                                .fill(nodeColor.opacity(0.75))
                                .frame(width: min(geo.size.width, geo.size.width * fraction(in: parentSize)))
                        }
                    }
                    .frame(width: 80, height: 8)
                } else if node.isLoading {
                    ProgressView()
                        .scaleEffect(0.5)
                        .frame(width: 80)
                }

                // Dimensione
                Text(node.sizeBytes > 0 ? node.sizeFormatted : (node.isLoading ? "…" : "-"))
                    .font(.callout.monospacedDigit())
                    .foregroundStyle(node.sizeBytes > 1_000_000_000 ? .red : .secondary)
                    .frame(width: 90, alignment: .trailing)
                    .padding(.leading, 8)
            }
            .padding(.vertical, 6)
            .padding(.trailing, 16)
            .background(rowBackground)
            .contentShape(Rectangle())
            .onTapGesture {
                guard !node.permissionDenied else { return }
                vm.toggle(node)
            }
            .onHover { isHovered = $0 }

            Divider()
                .padding(.leading, CGFloat(node.depth) * indentUnit + 10)

            // ── Figli (se espanso) ─────────────────────────────────────────
            if node.isExpanded && node.depth < Self.maxDepth {
                ForEach(node.children) { child in
                    TreeNodeView(
                        node: child,
                        parent: node,
                        vm: vm,
                        parentSize: node.sizeBytes,
                        onRequestDelete: onRequestDelete
                    )
                }
            }
        }
    }

    // MARK: Private

    private var expandButton: some View {
        Group {
            if node.isLoading {
                ProgressView()
                    .scaleEffect(0.55)
                    .frame(width: 16, height: 16)
            } else if node.isLoaded && node.children.isEmpty {
                Color.clear.frame(width: 16, height: 16)
            } else {
                Image(systemName: node.isExpanded ? "chevron.down" : "chevron.right")
                    .font(.caption2.bold())
                    .foregroundStyle(.secondary)
                    .frame(width: 16, height: 16)
                    .onTapGesture { vm.toggle(node) }
            }
        }
        .frame(width: 20)
    }

    private var nodeIcon: String {
        if node.permissionDenied { return "folder.fill.badge.questionmark" }
        // File vs directory
        var isDir: ObjCBool = false
        FileManager.default.fileExists(atPath: node.path, isDirectory: &isDir)
        if !isDir.boolValue { return fileIcon(name: node.name) }
        // Cartelle speciali
        switch node.name.lowercased() {
        case "library":  return "books.vertical.fill"
        case "downloads": return "arrow.down.circle.fill"
        case "documents": return "doc.fill"
        case "desktop":   return "desktopcomputer"
        case "deriveddata": return "hammer.fill"
        case ".trash", ".trash/": return "trash.fill"
        default:         return "folder.fill"
        }
    }

    private func fileIcon(name: String) -> String {
        let ext = (name as NSString).pathExtension.lowercased()
        switch ext {
        case "zip","gz","tar","bz2","xz","7z","rar": return "archivebox.fill"
        case "mp4","mov","avi","mkv","m4v":          return "video.fill"
        case "mp3","aac","m4a","flac","wav":         return "music.note"
        case "jpg","jpeg","png","gif","heic","webp": return "photo.fill"
        case "pdf":                                  return "doc.richtext.fill"
        case "dmg","pkg","iso":                      return "externaldrive.fill"
        default:                                     return "doc.fill"
        }
    }

    private var nodeColor: Color {
        switch node.sizeBytes {
        case ..<10_000_000:          return .green
        case 10_000_000..<100_000_000: return .yellow
        case 100_000_000..<1_000_000_000: return .orange
        default:                     return .red
        }
    }

    private var rowBackground: Color {
        node.isExpanded ? Color.accentColor.opacity(0.04) : Color.clear
    }

    private func fraction(in parent: Int64) -> Double {
        guard parent > 0 else { return 0 }
        return min(1.0, Double(node.sizeBytes) / Double(parent))
    }
}

