import SwiftUI

// MARK: - PermissionBannerView

struct PermissionBannerView: View {
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "lock.shield.fill")
                .foregroundStyle(.orange)
                .font(.system(size: 18))

            VStack(alignment: .leading, spacing: 1) {
                Text(lm[.permTitle])
                    .font(.callout.bold())
                Text(lm[.permSubtitle])
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button(lm[.permOpenSettings]) {
                NSWorkspace.shared.open(
                    URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles")!
                )
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.orange.opacity(0.12))
        .overlay(alignment: .bottom) {
            Divider()
        }
    }
}

// MARK: - WelcomeView

struct WelcomeView: View {
    @EnvironmentObject var lm: LanguageManager
    let onScan: () -> Void

    var body: some View {
        VStack(spacing: 32) {
            Image(systemName: "sparkles")
                .font(.system(size: 64))
                .foregroundStyle(.tertiary)
                .symbolRenderingMode(.hierarchical)

            VStack(spacing: 8) {
                Text(lm[.welcomeTitle])
                    .font(.largeTitle.bold())
                Text(lm[.welcomeSubtitle])
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }

            // Feature list
            VStack(alignment: .leading, spacing: 12) {
                featureRow(icon: "chevron.left.forwardslash.chevron.right",
                           color: .blue,
                           title: "VS Code / Cursor",
                           subtitle: "HTTP cache, compiled extension data, logs")
                featureRow(icon: "hammer.fill",
                           color: .indigo,
                           title: "Xcode + Simulators",
                           subtitle: "DerivedData, build cache, simulator devices")
                featureRow(icon: "globe",
                           color: .blue,
                           title: "Browser",
                           subtitle: lm[.welcomeFeatureBrowserSub])
                featureRow(icon: "arrow.down.circle.fill",
                           color: .mint,
                           title: "Downloads",
                           subtitle: lm[.welcomeFeatureDownloadsSub])
                featureRow(icon: "doc.text.fill",
                           color: .brown,
                           title: lm[.catSystemLogs],
                           subtitle: lm[.welcomeFeatureLogsSub])
                featureRow(icon: "app.badge.fill",
                           color: .pink,
                           title: lm[.catUnusedApps],
                           subtitle: lm[.welcomeFeatureUnusedSub])
                featureRow(icon: "icloud.fill",
                           color: .blue,
                           title: lm[.catiOSBackups],
                           subtitle: lm[.welcomeFeatureBackupsSub])
                featureRow(icon: "cup.and.saucer.fill",
                           color: .orange,
                           title: "Homebrew / npm / pip",
                           subtitle: lm[.welcomeFeaturePkgManagerSub])
                featureRow(icon: "trash.fill",
                           color: .red,
                           title: lm[.catTrash],
                           subtitle: lm[.welcomeFeatureTrashSub])
            }
            .padding(.horizontal, 48)

            Button(action: onScan) {
                Label(lm[.welcomeStartScan], systemImage: "magnifyingglass")
                    .font(.headline)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(40)
    }

    private func featureRow(icon: String, color: Color, title: String, subtitle: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).fontWeight(.medium)
                Text(subtitle).font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}

// MARK: - CleaningProgressView

struct CleaningProgressView: View {
    @EnvironmentObject var lm: LanguageManager
    let progress: CleanProgress

    var body: some View {
        VStack(spacing: 24) {
            Group {
                if #available(macOS 15, *) {
                    Image(systemName: "trash.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(.red.opacity(0.8))
                        .symbolEffect(.bounce, options: .repeating)
                } else {
                    Image(systemName: "trash.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(.red.opacity(0.8))
                }
            }

            Text(lm[.cleanTitle])
                .font(.title2.bold())

            VStack(spacing: 8) {
                ProgressView(value: progress.fraction)
                    .frame(width: 360)
                    .tint(.red)

                HStack {
                    Text(progress.currentItem)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    Spacer()
                    Text("\(progress.completed) / \(progress.total)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                .frame(width: 360)
            }

            Text(String(format: lm[.cleanFreedSoFar],
                        ByteCountFormatter.string(fromByteCount: progress.bytesFreed, countStyle: .file)))
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - CleanActionBar

/// Always-visible bottom bar of the Clean tab: what is selected, what will
/// happen to it, and the button that starts the clean-up after a confirmation.
struct CleanActionBar: View {
    @EnvironmentObject var lm: LanguageManager
    @ObservedObject var vm: CleanerViewModel
    @ObservedObject private var settings = AppSettings.shared
    @State private var isConfirming = false

    var body: some View {
        let count = vm.selectedItems.count
        let size = fmt(vm.selectedBytes)

        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 3) {
                Text(count == 0 ? lm[.barNothingSelected]
                     : count == 1 ? String(format: lm[.barSelectedOneFmt], size)
                     : String(format: lm[.barSelectedFmt], count, size))
                    .font(.headline)
                    .monospacedDigit()
                Label(settings.moveToTrash ? lm[.barModeTrash] : lm[.barModePermanent],
                      systemImage: settings.moveToTrash ? "trash" : "exclamationmark.triangle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                isConfirming = true
            } label: {
                Text(lm[.btnClean])
                    .frame(minWidth: 96)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(count == 0)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.bar)
        .overlay(alignment: .top) { Divider() }
        .confirmationDialog(count == 1 ? String(format: lm[.confirmTitleOneFmt], size)
                                       : String(format: lm[.confirmTitleFmt], count, size),
                            isPresented: $isConfirming,
                            titleVisibility: .visible) {
            Button(lm[.btnClean], role: .destructive) { vm.clean() }
            Button(lm[.uninCancel], role: .cancel) {}
        } message: {
            Text(confirmMessage)
        }
    }

    private var confirmMessage: String {
        var lines = [settings.moveToTrash ? lm[.confirmMsgTrash] : lm[.confirmMsgPermanent]]
        if settings.moveToTrash && vm.selectionIncludesTrash {
            lines.append(lm[.confirmMsgTrashItem])
        }
        let review = vm.selectedReviewCount
        if review > 0 {
            lines.append(String(format: lm[.confirmMsgReviewFmt], review))
        }
        return lines.joined(separator: "\n\n")
    }

    private func fmt(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }
}

// MARK: - DoneView

struct DoneView: View {
    @EnvironmentObject var lm: LanguageManager
    let result: CleanResult
    let onContinue: () -> Void

    private var hasWarnings: Bool { !result.failures.isEmpty }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Group {
                    if #available(macOS 15, *) {
                        statusIcon.symbolEffect(.bounce)
                    } else {
                        statusIcon
                    }
                }

                VStack(spacing: 8) {
                    Text(hasWarnings ? lm[.doneTitleWarnings] : lm[.doneTitle])
                        .font(.largeTitle.bold())

                    Text(lm[.doneFreedLabel])
                        .foregroundStyle(.secondary)

                    Text(fmt(result.bytesFreed))
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(result.bytesFreed > 0 ? .green : .secondary)

                    if result.diskFreeAfter > 0 {
                        Text(String(format: lm[.doneDiskFreeFmt],
                                    fmt(result.diskFreeBefore), fmt(result.diskFreeAfter)))
                            .font(.callout.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }

                // Moved, not freed: say so instead of counting it as space
                // gained.
                if result.bytesMovedToTrash > 0 {
                    Label(String(format: lm[.doneTrashedFmt], fmt(result.bytesMovedToTrash)),
                          systemImage: "trash")
                        .font(.callout)
                        .padding(12)
                        .frame(maxWidth: 460, alignment: .leading)
                        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 8))
                }

                if hasWarnings {
                    failuresBox
                }

                Button(action: onContinue) {
                    Label(lm[.doneShowResults], systemImage: "list.bullet")
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }
            .padding(40)
            .frame(maxWidth: .infinity)
        }
    }

    private var statusIcon: some View {
        Image(systemName: hasWarnings ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
            .font(.system(size: 72))
            .foregroundStyle(hasWarnings ? .orange : .green)
    }

    private var failuresBox: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(String(format: lm[.doneFailedFmt], result.failures.count),
                  systemImage: "exclamationmark.triangle.fill")
                .font(.callout.bold())
                .foregroundStyle(.orange)

            ForEach(result.failures, id: \.self) { failure in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Image(systemName: "minus.circle.fill")
                        .foregroundStyle(.orange)
                        .font(.caption)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(failure.name)
                            .font(.callout)
                        Text(failure.isPermission ? lm[.failPermission] : failure.reason)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if failure.bytesLeft > 0 {
                        Text(fmt(failure.bytesLeft))
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
            }

            if result.hasPermissionFailures {
                Button(lm[.doneOpenFullDisk]) {
                    NSWorkspace.shared.open(
                        URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles")!
                    )
                }
                .font(.caption)
                .buttonStyle(.link)
            }
        }
        .padding(12)
        .frame(maxWidth: 460, alignment: .leading)
        .background(Color.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
    }

    private func fmt(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }
}
