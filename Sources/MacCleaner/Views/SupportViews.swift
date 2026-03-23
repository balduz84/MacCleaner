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

// MARK: - DoneView

struct DoneView: View {
    @EnvironmentObject var lm: LanguageManager
    let bytesFreed: Int64
    let skippedItems: [String]
    let onRescan: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Group {
                    if #available(macOS 15, *) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(.green)
                            .symbolEffect(.bounce)
                    } else {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(.green)
                    }
                }

                VStack(spacing: 8) {
                    Text(lm[.doneTitle])
                        .font(.largeTitle.bold())

                    Text(lm[.doneFreedLabel])
                        .foregroundStyle(.secondary)

                    Text(ByteCountFormatter.string(fromByteCount: bytesFreed, countStyle: .file))
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(.green)
                }

                if !skippedItems.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Label(String(format: lm[.doneSkippedFmt], skippedItems.count),
                              systemImage: "lock.fill")
                            .font(.callout.bold())
                            .foregroundStyle(.orange)

                        ForEach(skippedItems, id: \.self) { name in
                            HStack(spacing: 6) {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundStyle(.orange)
                                    .font(.caption)
                                Text(name)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Button(lm[.doneOpenFullDisk]) {
                            NSWorkspace.shared.open(
                                URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles")!
                            )
                        }
                        .font(.caption)
                        .buttonStyle(.plain)
                        .foregroundStyle(Color.accentColor)
                    }
                    .padding(12)
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(8)
                    .frame(maxWidth: 420)
                }

                Button(action: onRescan) {
                    Label(lm[.doneNewScan], systemImage: "arrow.clockwise")
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }
            .padding(40)
            .frame(maxWidth: .infinity)
        }
    }
}
