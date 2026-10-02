import SwiftUI
import AppKit

// MARK: - SettingsView

struct SettingsView: View {
    @EnvironmentObject var lm: LanguageManager
    @ObservedObject private var settings = AppSettings.shared

    @State private var logEntries: [DeletionRecord] = []
    @State private var logTotal: Int64 = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {

                Text(lm[.settTitle])
                    .font(.largeTitle.bold())

                languageCard
                safetyCard
                scannersCard
                thresholdsCard
                exclusionsCard
                logCard

                Spacer(minLength: 8)
            }
            .padding(28)
            .frame(maxWidth: 780, alignment: .leading)
        }
        .frame(maxWidth: .infinity)
        .onAppear(perform: reloadLog)
    }

    // MARK: - Language

    private var languageCard: some View {
        SettingsCard(icon: "globe", title: lm[.settLanguageSection], subtitle: lm[.settLanguageDesc]) {
            VStack(spacing: 0) {
                ForEach(AppLanguage.allCases) { lang in
                    LanguageRow(lang: lang, isSelected: lm.language == lang) {
                        lm.language = lang
                    }
                    if lang != AppLanguage.allCases.last {
                        Divider().padding(.leading, 46)
                    }
                }
            }
            .background(.quaternary.opacity(0.25), in: RoundedRectangle(cornerRadius: 10))
        }
    }

    // MARK: - Safety

    private var safetyCard: some View {
        SettingsCard(icon: "shield.lefthalf.filled", title: lm[.settSafetySection], subtitle: nil) {
            VStack(alignment: .leading, spacing: 14) {
                ToggleRow(title: lm[.settMoveToTrash],
                          subtitle: lm[.settMoveToTrashDesc],
                          isOn: $settings.moveToTrash)
                Divider()
                ToggleRow(title: lm[.settLogDeletions],
                          subtitle: lm[.settLogDeletionsDesc],
                          isOn: $settings.logDeletions)
            }
        }
    }

    // MARK: - Optional scanners

    private var scannersCard: some View {
        SettingsCard(icon: "magnifyingglass.circle",
                     title: lm[.settScannersSection],
                     subtitle: lm[.settScannersDesc]) {
            VStack(alignment: .leading, spacing: 12) {
                ToggleRow(title: lm[.catLanguageFiles], subtitle: lm[.descLanguageFiles],
                          isOn: $settings.scanLanguageFiles)
                ToggleRow(title: lm[.catNodeModules], subtitle: lm[.descNodeModules],
                          isOn: $settings.scanNodeModules)
                ToggleRow(title: lm[.catBuildArtifacts], subtitle: lm[.descBuildArtifacts],
                          isOn: $settings.scanBuildArtifacts)
                ToggleRow(title: lm[.catGitWorktrees], subtitle: lm[.descGitWorktrees],
                          isOn: $settings.scanGitWorktrees)
                ToggleRow(title: lm[.catLargeFiles], subtitle: lm[.descLargeFiles],
                          isOn: $settings.scanLargeFiles)
                ToggleRow(title: lm[.catTempFiles], subtitle: lm[.descTempFiles],
                          isOn: $settings.scanTempFiles)
                ToggleRow(title: lm[.catDuplicates], subtitle: lm[.settDuplicatesWarning],
                          isOn: $settings.scanDuplicates)
            }
        }
    }

    // MARK: - Thresholds

    private var thresholdsCard: some View {
        SettingsCard(icon: "slider.horizontal.3",
                     title: lm[.settThresholds],
                     subtitle: lm[.settThresholdsDesc]) {
            VStack(alignment: .leading, spacing: 10) {
                StepperRow(title: lm[.settUnusedAppMonths], unit: lm[.settMonthsUnit],
                           value: $settings.unusedAppMonths, range: 1...36, step: 1)
                StepperRow(title: lm[.settDownloadMinMB], unit: lm[.settMBUnit],
                           value: $settings.downloadMinMB, range: 10...5_000, step: 50)
                StepperRow(title: lm[.settLargeFileMinMB], unit: lm[.settMBUnit],
                           value: $settings.largeFileMinMB, range: 50...20_000, step: 100)
                StepperRow(title: lm[.settNodeModulesDays], unit: lm[.settDaysUnit],
                           value: $settings.nodeModulesDays, range: 0...365, step: 5)
                StepperRow(title: lm[.settWorktreeDays], unit: lm[.settDaysUnit],
                           value: $settings.worktreeDays, range: 0...180, step: 1)
                StepperRow(title: lm[.settDuplicateMinMB], unit: lm[.settMBUnit],
                           value: $settings.duplicateMinMB, range: 1...1_000, step: 1)
            }
        }
    }

    // MARK: - Exclusions

    private var exclusionsCard: some View {
        SettingsCard(icon: "hand.raised.fill",
                     title: lm[.settExclusions],
                     subtitle: lm[.settExclusionsDesc]) {
            VStack(alignment: .leading, spacing: 10) {
                if settings.excludedPaths.isEmpty {
                    Text(lm[.settNoExclusions])
                        .font(.callout)
                        .foregroundStyle(.secondary)
                } else {
                    VStack(spacing: 0) {
                        ForEach(settings.excludedPaths, id: \.self) { path in
                            HStack(spacing: 8) {
                                Image(systemName: "folder.fill")
                                    .foregroundStyle(.secondary)
                                    .font(.system(size: 11))
                                Text(path)
                                    .font(.callout)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                Spacer()
                                Button {
                                    settings.removeExclusion(path)
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundStyle(.red)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            if path != settings.excludedPaths.last {
                                Divider().padding(.leading, 28)
                            }
                        }
                    }
                    .background(.quaternary.opacity(0.25), in: RoundedRectangle(cornerRadius: 10))
                }

                Button(lm[.settAddExclusion], systemImage: "plus") {
                    pickExclusion()
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
    }

    private func pickExclusion() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = true
        panel.allowsMultipleSelection = true
        guard panel.runModal() == .OK else { return }
        for url in panel.urls { settings.addExclusion(url.path) }
    }

    // MARK: - Deletion log

    private var logCard: some View {
        SettingsCard(icon: "list.bullet.clipboard",
                     title: lm[.settLogSection],
                     subtitle: String(format: lm[.settLogTotalFmt],
                                      ByteCountFormatter.string(fromByteCount: logTotal, countStyle: .file))) {
            VStack(alignment: .leading, spacing: 10) {
                if logEntries.isEmpty {
                    Text(lm[.settLogEmpty])
                        .font(.callout)
                        .foregroundStyle(.secondary)
                } else {
                    VStack(spacing: 0) {
                        ForEach(logEntries.prefix(12)) { entry in
                            HStack(spacing: 8) {
                                Image(systemName: entry.succeeded
                                      ? (entry.movedToTrash ? "trash" : "xmark.bin")
                                      : "exclamationmark.triangle")
                                    .font(.system(size: 11))
                                    .foregroundStyle(entry.succeeded ? Color.secondary : Color.orange)
                                    .frame(width: 16)
                                VStack(alignment: .leading, spacing: 0) {
                                    Text(entry.displayName).font(.callout).lineLimit(1)
                                    Text(entry.path)
                                        .font(.caption2)
                                        .foregroundStyle(.tertiary)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                }
                                Spacer()
                                Text(entry.sizeFormatted)
                                    .font(.caption.monospacedDigit())
                                    .foregroundStyle(.secondary)
                                Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            Divider().padding(.leading, 28)
                        }
                    }
                    .background(.quaternary.opacity(0.25), in: RoundedRectangle(cornerRadius: 10))
                }

                HStack(spacing: 8) {
                    Button(lm[.settOpenLog], systemImage: "folder") {
                        NSWorkspace.shared.activateFileViewerSelecting([DeletionLogService.shared.logURL])
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Button(lm[.settClearLog], systemImage: "trash") {
                        DeletionLogService.shared.clear()
                        reloadLog()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .disabled(logEntries.isEmpty)
                }
            }
        }
    }

    private func reloadLog() {
        logEntries = DeletionLogService.shared.recent(limit: 60)
        logTotal   = DeletionLogService.shared.totalBytesFreed()
    }
}

// MARK: - SettingsCard

private struct SettingsCard<Content: View>: View {
    let icon: String
    let title: String
    let subtitle: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.headline)
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            content
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - ToggleRow

private struct ToggleRow: View {
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.callout.weight(.medium))
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 12)
            Toggle("", isOn: $isOn)
                .toggleStyle(.switch)
                .labelsHidden()
        }
    }
}

// MARK: - StepperRow

private struct StepperRow: View {
    let title: String
    let unit: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    let step: Int

    var body: some View {
        HStack(spacing: 12) {
            Text(title).font(.callout)
            Spacer(minLength: 12)
            Text("\(value) \(unit)")
                .font(.callout.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(minWidth: 84, alignment: .trailing)
            Stepper("", value: $value, in: range, step: step)
                .labelsHidden()
        }
    }
}

// MARK: - LanguageRow

private struct LanguageRow: View {
    let lang: AppLanguage
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(lang.flag)
                    .font(.title2)
                    .frame(width: 28)

                Text(lang.displayName)
                    .font(.body)
                    .foregroundStyle(.primary)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.accentColor)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(isSelected ? Color.accentColor.opacity(0.08) : Color.clear)
    }
}
