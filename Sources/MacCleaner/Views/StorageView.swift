import SwiftUI

// MARK: - StorageView

struct StorageView: View {
    @EnvironmentObject var lm: LanguageManager
    @EnvironmentObject var vm: AppScanStore

    /// Called when user taps a category row. Passes (paths, localizedTitle).
    var onNavigate: (([String], String) -> Void)? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {

                // ── Titolo ─────────────────────────────────────────────────
                Text(lm[.storTitle])
                    .font(.largeTitle.bold())

                // ── Disco ──────────────────────────────────────────────────
                diskCard
                // ── Volumi APFS ────────────────────────────────────────
                if !vm.apfsVolumes.isEmpty {
                    apfsCard
                }
                // ── Legenda categorie ──────────────────────────────────────
                if !vm.isScanning {
                    categoriesList
                }
            }
            .padding(28)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onAppear {
            // Auto-scan only if no scan has ever been run yet.
            // If the Clean tab already triggered a scan, categories is
            // non-empty (skeleton or final data) and we leave it alone.
            if vm.categories.isEmpty && vm.state == .idle {
                vm.scan()
            }
        }
    }

    // MARK: - Disk Card

    private var diskCard: some View {
        VStack(alignment: .leading, spacing: 14) {

            // Header
            HStack {
                Image(systemName: "internaldrive.fill")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(lm[.storDiskLabel])
                        .font(.headline)
                    if vm.isScanning {
                        Text(lm[.storScanning])
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Text(String(format: lm[.storTotalFree],
                                    ByteCountFormatter.string(fromByteCount: vm.diskFree, countStyle: .file)))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                if vm.isScanning {
                    ProgressView().scaleEffect(0.7)
                } else {
                    Button {
                        vm.scan()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                }
            }

            // Barra
            storageBar

            // Totale
            if !vm.isScanning, vm.diskTotal > 0 {
                Text(String(format: lm[.storTotalUsed],
                            ByteCountFormatter.string(fromByteCount: vm.diskUsed, countStyle: .file),
                            ByteCountFormatter.string(fromByteCount: vm.diskTotal, countStyle: .file)))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - APFS Volumes Card

    private var apfsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack(spacing: 10) {
                Image(systemName: "square.stack.3d.up.fill")
                    .font(.body)
                    .foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 1) {
                    Text("APFS Volumes")
                        .font(.headline)
                    Text("What's behind the \"Other\" space")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 12)

            Divider()

            ForEach(vm.apfsVolumes) { vol in
                APFSVolumeRow(vol: vol)
                if vol.id != vm.apfsVolumes.last?.id {
                    Divider().padding(.leading, 56)
                }
            }
        }
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Storage Bar

    private var storageBar: some View {
        GeometryReader { geo in
            let pad: CGFloat = 6
            let barWidth = geo.size.width - pad * 2

            ZStack(alignment: .leading) {
                if vm.isScanning {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(.separatorColor).opacity(0.25))
                        .shimmer()
                } else {
                    HStack(spacing: 1) {
                        let displayCats = vm.categories.filter { $0.id != .storFree }
                        let free = vm.categories.first(where: { $0.id == .storFree })

                        ForEach(displayCats) { cat in
                            let w = max(1, barWidth * cat.fraction)
                            RoundedRectangle(cornerRadius: 3)
                                .fill(cat.color)
                                .frame(width: w)
                                .help(localizedName(cat.id) + ": " +
                                      ByteCountFormatter.string(fromByteCount: cat.bytes, countStyle: .file))
                        }
                        if let free {
                            let w = max(1, barWidth * free.fraction)
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color(.separatorColor).opacity(0.15))
                                .frame(width: w)
                        }
                    }
                }
            }
            .frame(width: barWidth, height: 26)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.black.opacity(0.18), lineWidth: 1))
            .position(x: geo.size.width / 2, y: 13)
        }
        .frame(height: 26)
    }

    // MARK: - Categories list

    private var categoriesList: some View {
        LazyVStack(spacing: 0) {
            ForEach(vm.categories.filter { $0.id != .storFree }) { cat in
                let isNavigable = !cat.paths.isEmpty && cat.id != .storOther && !cat.isCalculating
                StorageCategoryRow(cat: cat,
                                   name: localizedName(cat.id),
                                   subtitle: categorySubtitle(cat.id),
                                   isNavigable: isNavigable)
                .contentShape(Rectangle())
                .onTapGesture {
                    if isNavigable {
                        onNavigate?(cat.paths, localizedName(cat.id))
                    }
                }
                if cat.id != vm.categories.filter({ $0.id != .storFree }).last?.id {
                    Divider().padding(.leading, 48)
                }
            }
        }
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Helpers

    private func localizedName(_ key: LKey) -> String {
        lm[key]
    }

    // Short subtitle shown under each category name.
    // These are intentionally technical (paths/examples) so they stay in English.
    private func categorySubtitle(_ id: LKey) -> String {
        switch id {
        case .storApps:        return "/Applications, ~/Applications"
        case .storAppData:     return "~/Library/Application Support, Containers, Group Containers"
        case .storDeveloper:   return "~/Library/Developer, Xcode archives, Simulators"
        case .storDocuments:   return "~/Documents, ~/Desktop, ~/Downloads"
        case .storPhotosVideos:return "~/Pictures, Photos library"
        case .storMusic:       return "~/Music, Apple Music library"
        case .storMovies:      return "~/Movies"
        case .storCaches:      return "~/Library/Caches, /Library/Caches, /private/var/folders"
        case .storLogs:        return "~/Library/Logs, /var/log, /private/var/log"
        case .storiOSBackups:  return "~/Library/Application Support/MobileSync/Backup"
        case .storTrash:       return "~/.Trash, /.Trashes"
        case .storSystem:      return "/private/var/db, /System/Library/dyld, system daemons"
        case .storOther:       return "APFS snapshots, sealed system volume, unscanned files"
        default:               return ""
        }
    }
}

// MARK: - APFSVolumeRow

private struct APFSVolumeRow: View {
    let vol: APFSVolume
    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { expanded.toggle() }
            } label: {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(vol.role.color.opacity(0.15))
                            .frame(width: 34, height: 34)
                        Image(systemName: vol.role.icon)
                            .foregroundStyle(vol.role.color)
                            .font(.system(size: 15, weight: .semibold))
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(vol.role.displayName)
                            .font(.body)
                            .foregroundStyle(.primary)
                        HStack(spacing: 6) {
                            Text(vol.sizeFormatted)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("·")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                            Text(vol.diskID)
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                                .monospacedDigit()
                        }
                    }

                    Spacer()

                    // Badge non-cleanable
                    if !vol.role.isCleanable {
                        Text("System")
                            .font(.caption2)
                            .fontWeight(.medium)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(.separatorColor).opacity(0.2),
                                        in: RoundedRectangle(cornerRadius: 4))
                            .foregroundStyle(.secondary)
                    }

                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .rotationEffect(.degrees(expanded ? 90 : 0))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if expanded {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "info.circle")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.top, 1)
                    Text(vol.role.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
                .padding(.leading, 48)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

// MARK: - StorageCategoryRow

private struct StorageCategoryRow: View {
    let cat: StorageCategory
    let name: String
    let subtitle: String
    var isNavigable: Bool = false

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(cat.color.opacity(0.15))
                    .frame(width: 34, height: 34)
                Image(systemName: cat.icon)
                    .foregroundStyle(cat.color)
                    .font(.system(size: 15, weight: .semibold))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.body)
                if cat.isCalculating {
                    Text("—")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    HStack(spacing: 6) {
                        Text(ByteCountFormatter.string(fromByteCount: cat.bytes, countStyle: .file))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if !subtitle.isEmpty {
                            Text("·")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                            Text(subtitle)
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                                .lineLimit(1)
                        }
                    }
                }
            }

            Spacer()

            // Chevron for navigable rows, mini bar for others
            if isNavigable {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .padding(.leading, 4)
            } else if !cat.isCalculating && cat.fraction > 0 {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color(.separatorColor).opacity(0.2))
                            .frame(height: 6)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(cat.color)
                            .frame(width: max(4, geo.size.width * min(1, cat.fraction)), height: 6)
                    }
                }
                .frame(width: 80, height: 6)
            } else if cat.isCalculating {
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color(.separatorColor).opacity(0.2))
                    .frame(width: 80, height: 6)
                    .shimmer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Shimmer modifier

private struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = -1

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geo in
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0),
                            Color.white.opacity(0.4),
                            Color.white.opacity(0),
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geo.size.width * 0.6)
                    .offset(x: phase * (geo.size.width + geo.size.width * 0.6))
                    .animation(.linear(duration: 1.2).repeatForever(autoreverses: false), value: phase)
                }
                .clipShape(RoundedRectangle(cornerRadius: 6))
            )
            .onAppear { phase = 1 }
    }
}

private extension View {
    func shimmer() -> some View {
        modifier(ShimmerModifier())
    }
}
