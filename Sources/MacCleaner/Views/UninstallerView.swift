import SwiftUI

// MARK: - UninstallerView

/// Two-pane app uninstaller: applications on the left, everything the selected
/// app scattered across the disk on the right.
struct UninstallerView: View {

    @EnvironmentObject var lm: LanguageManager
    @StateObject private var vm = UninstallerViewModel()
    @State private var showConfirm = false

    var body: some View {
        HSplitView {
            appList
                .frame(minWidth: 280, idealWidth: 320, maxWidth: 420)
            detail
                .frame(minWidth: 420, maxWidth: .infinity)
        }
        .task {
            if vm.apps.isEmpty { vm.loadApps() }
        }
    }

    // MARK: Left pane

    private var appList: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                    .font(.system(size: 12))
                TextField(lm[.uninSearch], text: $vm.searchText)
                    .textFieldStyle(.plain)
                if !vm.searchText.isEmpty {
                    Button {
                        vm.searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.tertiary)
                    }
                    .buttonStyle(.plain)
                }
                Button {
                    vm.loadApps()
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(.plain)
                .disabled(vm.isScanningApps)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)

            Divider()

            if vm.isScanningApps && vm.apps.isEmpty {
                VStack(spacing: 10) {
                    ProgressView()
                    Text(lm[.uninScanning])
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(vm.filteredApps, selection: Binding(
                    get: { vm.selectedApp },
                    set: { if let app = $0 { vm.select(app) } }
                )) { app in
                    AppRow(app: app, isSelected: vm.selectedApp == app)
                        .contentShape(Rectangle())
                        .onTapGesture { vm.select(app) }
                        .tag(app)
                }
                .listStyle(.inset)
            }

            Divider()

            HStack {
                Text(String(format: lm[.uninAppsFoundFmt],
                            vm.apps.count,
                            ByteCountFormatter.string(fromByteCount: vm.totalAppBytes, countStyle: .file)))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
        }
    }

    // MARK: Right pane

    @ViewBuilder
    private var detail: some View {
        if let app = vm.selectedApp {
            residualDetail(app)
        } else {
            VStack(spacing: 14) {
                Image(systemName: "trash.square")
                    .font(.system(size: 52))
                    .foregroundStyle(.tertiary)
                Text(lm[.uninTitle]).font(.title2.bold())
                Text(lm[.uninSubtitle])
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Text(lm[.uninSelectPrompt])
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(40)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func residualDetail(_ app: InstalledApp) -> some View {
        VStack(spacing: 0) {
            // ── Header ────────────────────────────────────────────────────
            HStack(spacing: 14) {
                if let icon = app.icon {
                    Image(nsImage: icon)
                        .resizable()
                        .frame(width: 52, height: 52)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(app.name).font(.title2.bold())
                    if let bundleID = app.bundleID {
                        Text(bundleID)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .textSelection(.enabled)
                    }
                    HStack(spacing: 12) {
                        if let version = app.version {
                            Text("\(lm[.uninVersion]) \(version)")
                        }
                        Text("\(lm[.uninLastUsed]): \(app.lastUsedFormatted)")
                    }
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                }
                Spacer()
                Button(lm[.uninShowInFinder]) {
                    NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: app.path)])
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)

            if app.isAppleApp {
                Label(lm[.uninSystemApp], systemImage: "lock.fill")
                    .font(.callout)
                    .foregroundStyle(.orange)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)
            }

            Divider()

            if vm.isScanningResiduals {
                VStack(spacing: 10) {
                    ProgressView()
                    Text(lm[.uninScanResiduals]).font(.callout).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                residualList
            }

            Divider()
            footer(app)
        }
    }

    private var residualList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ForEach(vm.residualsByKind, id: \.kind) { group in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            Image(systemName: group.kind.icon)
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                            Text(lm[group.kind.titleKey])
                                .font(.caption.bold())
                                .foregroundStyle(.secondary)
                            Text(ByteCountFormatter.string(
                                fromByteCount: group.files.reduce(0) { $0 + $1.sizeBytes },
                                countStyle: .file))
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }

                        VStack(spacing: 0) {
                            ForEach(group.files) { file in
                                ResidualRow(file: file) { vm.toggle(file) }
                                if file != group.files.last {
                                    Divider().padding(.leading, 34)
                                }
                            }
                        }
                        .background(.quaternary.opacity(0.25), in: RoundedRectangle(cornerRadius: 9))
                    }
                }
            }
            .padding(20)
        }
    }

    private func footer(_ app: InstalledApp) -> some View {
        HStack(spacing: 10) {
            Button(lm[.itemSelectAll])    { vm.setAll(true) }
                .buttonStyle(.bordered).controlSize(.small)
            Button(lm[.itemDeselectAll])  { vm.setAll(false) }
                .buttonStyle(.bordered).controlSize(.small)
            if vm.isApplicationSelected {
                Button(lm[.uninKeepApp]) { vm.keepApplication() }
                    .buttonStyle(.bordered).controlSize(.small)
            }

            Spacer()

            if let result = vm.lastResult {
                VStack(alignment: .trailing, spacing: 1) {
                    Text(String(format: lm[.uninDoneFmt], result.removed,
                                ByteCountFormatter.string(fromByteCount: result.bytesFreed, countStyle: .file)))
                        .font(.caption)
                        .foregroundStyle(.green)
                    if !result.failed.isEmpty {
                        Text(String(format: lm[.uninFailedFmt], result.failed.count))
                            .font(.caption2)
                            .foregroundStyle(.orange)
                    }
                }
            }

            Button {
                showConfirm = true
            } label: {
                Label(String(format: lm[.uninUninstallFmt],
                             ByteCountFormatter.string(fromByteCount: vm.selectedResidualBytes, countStyle: .file)),
                      systemImage: "trash.fill")
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
            .disabled(vm.selectedResidualCount == 0 || (app.isAppleApp && vm.isApplicationSelected))
            .confirmationDialog(lm[.uninConfirmTitle], isPresented: $showConfirm) {
                Button(lm[.uninConfirm], role: .destructive) { vm.uninstall() }
                Button(lm[.uninCancel], role: .cancel) {}
            } message: {
                Text(String(format: lm[.uninConfirmMsgFmt], vm.selectedResidualCount,
                            ByteCountFormatter.string(fromByteCount: vm.selectedResidualBytes, countStyle: .file)))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}

// MARK: - AppRow

private struct AppRow: View {
    let app: InstalledApp
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 10) {
            if let icon = app.icon {
                Image(nsImage: icon).resizable().frame(width: 28, height: 28)
            } else {
                Image(systemName: "app.dashed").frame(width: 28, height: 28)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(app.name).font(.body).lineLimit(1)
                Text(app.lastUsedFormatted)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            Spacer()
            Text(app.sizeFormatted)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
            if app.isAppleApp {
                Image(systemName: "lock.fill")
                    .font(.system(size: 9))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 3)
    }
}

// MARK: - ResidualRow

private struct ResidualRow: View {
    let file: ResidualFile
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onToggle) {
                Image(systemName: file.isSelected ? "checkmark.square.fill" : "square")
                    .font(.system(size: 15))
                    .foregroundStyle(file.isSelected ? Color.accentColor : Color.secondary)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 1) {
                Text(file.name).font(.callout).lineLimit(1)
                Text(file.path)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            Spacer()

            Text(file.sizeFormatted)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .contentShape(Rectangle())
        .onTapGesture(perform: onToggle)
    }
}
