import SwiftUI

// MARK: - StorageView

/// Where the used space goes: the Data volume split into categories that never
/// overlap, the part this app cannot read, and the volumes macOS keeps for
/// itself. Every figure adds up to the "used" total of the disk.
struct StorageView: View {
    @EnvironmentObject var lm: LanguageManager
    @EnvironmentObject var vm: AppScanStore

    /// Called when user taps a category row. Passes (paths, localizedTitle).
    var onNavigate: (([String], String) -> Void)? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                summaryCard
                dataCard
                if !vm.macOSVolumes.isEmpty {
                    macOSCard
                }
            }
            .padding(28)
            .frame(maxWidth: 920, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            if vm.categories.isEmpty && !vm.isStorageScanning {
                vm.scanStorage()
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text(lm[.storTitle])
                .font(.largeTitle.bold())
            Spacer()
            if vm.isStorageScanning {
                ProgressView()
                    .controlSize(.small)
            } else {
                Button {
                    vm.rescanStorage()
                } label: {
                    Label(lm[.btnRescan], systemImage: "arrow.clockwise")
                }
            }
        }
    }

    // MARK: - Summary

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Label(lm[.storDiskLabel], systemImage: "internaldrive.fill")
                    .font(.headline)
                Spacer()
                Text(String(format: lm[.storTotalUsed], fmt(vm.diskUsed), fmt(vm.diskTotal)))
                    .font(.callout.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            usageBar

            HStack(spacing: 16) {
                legend(color: Self.macOSColor, text: String(format: lm[.storMacOSSectionFmt], fmt(vm.macOSBytes)))
                legend(color: .accentColor, text: String(format: lm[.storDataSectionFmt], fmt(vm.dataVolumeBytes)))
                legend(color: Color(.separatorColor), text: String(format: lm[.storTotalFree], fmt(vm.diskFree)))
                Spacer()
            }
            .font(.caption)

            if vm.isStorageScanning {
                Text(String(format: lm[.storMeasuringFmt], fmt(vm.measuredBytes), fmt(vm.dataVolumeBytes)))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    /// One segment per category, then the unreadable part, macOS and the free
    /// space, all to the same scale.
    private var usageBar: some View {
        let segments: [BarSegment] =
            vm.categories.map { BarSegment(id: $0.id.rawValue, color: $0.color, bytes: $0.bytes, label: lm[$0.id]) }
            + [BarSegment(id: "unreadable", color: Color(.separatorColor).opacity(0.7),
                          bytes: vm.unreadableBytes, label: lm[.storUnreadable]),
               BarSegment(id: "macos", color: Self.macOSColor, bytes: vm.macOSBytes, label: "macOS"),
               BarSegment(id: "free", color: Color(.separatorColor).opacity(0.18),
                          bytes: vm.diskFree, label: lm[.storFree])]
        let total = max(1, segments.reduce(Int64(0)) { $0 + $1.bytes })

        return GeometryReader { geo in
            HStack(spacing: 1) {
                ForEach(segments.filter { $0.bytes > 0 }) { segment in
                    Rectangle()
                        .fill(segment.color)
                        .frame(width: max(1, geo.size.width * Double(segment.bytes) / Double(total)))
                        .help("\(segment.label): \(fmt(segment.bytes))")
                }
            }
        }
        .frame(height: 22)
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    // MARK: - Data volume

    private var dataCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader(String(format: lm[.storDataSectionFmt], fmt(vm.dataVolumeBytes)), note: nil)
            Divider()

            if vm.categories.isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding(24)
            }

            ForEach(vm.categories) { cat in
                StorageRow(icon: cat.icon, tint: cat.color,
                           title: lm[cat.id], detail: description(of: cat.id),
                           bytes: cat.bytes, fraction: fraction(cat.bytes, of: vm.dataVolumeBytes),
                           isNavigable: !cat.paths.isEmpty)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        guard !cat.paths.isEmpty else { return }
                        onNavigate?(cat.paths, lm[cat.id])
                    }
                    .help(cat.paths.isEmpty ? "" : lm[.storOpenInAnalysis])
                Divider().padding(.leading, storageRowTextInset)
            }

            // What the walk could not read, so the rows still add up.
            if vm.unreadableBytes > 500_000_000 {
                StorageRow(icon: "lock.fill", tint: .gray,
                           title: lm[.storUnreadable], detail: lm[.storDescUnreadable],
                           bytes: vm.unreadableBytes,
                           fraction: fraction(vm.unreadableBytes, of: vm.dataVolumeBytes)) {
                    Button(lm[.permOpenSettings]) {
                        NSWorkspace.shared.open(
                            URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles")!)
                    }
                    .controlSize(.small)
                }
            }
        }
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - macOS volumes

    private var macOSCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader(String(format: lm[.storMacOSSectionFmt], fmt(vm.macOSBytes)),
                          note: lm[.storMacOSNote])
            Divider()
            ForEach(vm.macOSVolumes) { volume in
                let text = volumeText(volume.role)
                StorageRow(icon: volume.role.icon, tint: Self.macOSColor,
                           title: text.title, detail: text.detail,
                           bytes: volume.bytes, fraction: fraction(volume.bytes, of: vm.macOSBytes))
                if volume.id != vm.macOSVolumes.last?.id {
                    Divider().padding(.leading, storageRowTextInset)
                }
            }
        }
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Helpers

    /// Darker than the "System" category, which sits next to it in the bar.
    private static let macOSColor = Color(red: 0.3, green: 0.3, blue: 0.34)

    private func sectionHeader(_ title: String, note: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.headline)
                .monospacedDigit()
            if let note {
                Text(note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func legend(color: Color, text: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(text)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }

    private func fraction(_ part: Int64, of whole: Int64) -> Double {
        whole > 0 ? min(1, Double(part) / Double(whole)) : 0
    }

    private func fmt(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }

    private func description(of category: LKey) -> String {
        switch category {
        case .storApps:          return lm[.storDescApps]
        case .storDocuments:     return lm[.storDescDocuments]
        case .storDeveloper:     return lm[.storDescDeveloper]
        case .storAppData:       return lm[.storDescAppData]
        case .storCloud:         return lm[.storDescCloud]
        case .storCaches:        return lm[.storDescCaches]
        case .storLogs:          return lm[.storDescLogs]
        case .storPhotosVideos:  return lm[.storDescPhotos]
        case .storMusic:         return lm[.storDescMusic]
        case .storMovies:        return lm[.storDescMovies]
        case .storiOSBackups:    return lm[.storDescBackups]
        case .storTrash:         return lm[.storDescTrash]
        case .storSystem:        return lm[.storDescSystem]
        case .storPendingUpdate: return lm[.storDescPendingUpdate]
        case .storHomeOther:     return lm[.storDescHomeOther]
        default:                 return ""
        }
    }

    private func volumeText(_ role: APFSVolume.Role) -> (title: String, detail: String) {
        switch role {
        case .system:   return (lm[.storVolSystem], lm[.storVolSystemDesc])
        case .preboot:  return (lm[.storVolPreboot], lm[.storVolPrebootDesc])
        case .vm:       return (lm[.storVolVM], lm[.storVolVMDesc])
        case .recovery: return (lm[.storVolRecovery], lm[.storVolRecoveryDesc])
        case .data, .unknown: return (lm[.storVolOther], lm[.storVolOtherDesc])
        }
    }
}

// MARK: - StorageRow

/// Where the text of a `StorageRow` starts, so separators line up with it.
private let storageRowTextInset: CGFloat = 16 + 28 + 12

private struct BarSegment: Identifiable {
    let id: String
    let color: Color
    let bytes: Int64
    let label: String
}

private struct StorageRow<Accessory: View>: View {
    let icon: String
    let tint: Color
    let title: String
    let detail: String
    let bytes: Int64
    let fraction: Double
    var isNavigable: Bool = false
    @ViewBuilder var accessory: () -> Accessory

    var body: some View {
        HStack(spacing: 12) {
            CategoryIcon(symbol: icon, tint: tint, size: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 16)

            accessory()

            VStack(alignment: .trailing, spacing: 5) {
                Text(ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file))
                    .font(.callout.monospacedDigit())
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color(.separatorColor).opacity(0.25))
                        Capsule().fill(tint)
                            .frame(width: max(3, geo.size.width * fraction))
                    }
                }
                .frame(width: 90, height: 4)
            }

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .opacity(isNavigable ? 1 : 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
}

extension StorageRow where Accessory == EmptyView {
    init(icon: String, tint: Color, title: String, detail: String,
         bytes: Int64, fraction: Double, isNavigable: Bool = false) {
        self.init(icon: icon, tint: tint, title: title, detail: detail,
                  bytes: bytes, fraction: fraction, isNavigable: isNavigable,
                  accessory: { EmptyView() })
    }
}
