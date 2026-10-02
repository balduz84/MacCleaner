import SwiftUI

// MARK: - SystemSection

enum SystemSection: String, CaseIterable, Identifiable {
    case monitor, processes, startup, maintenance

    var id: String { rawValue }

    var titleKey: LKey {
        switch self {
        case .monitor:     return .sysMonitor
        case .processes:   return .sysProcesses
        case .startup:     return .sysStartup
        case .maintenance: return .sysMaintenance
        }
    }

    var icon: String {
        switch self {
        case .monitor:     return "gauge.with.dots.needle.50percent"
        case .processes:   return "list.bullet.rectangle"
        case .startup:     return "power"
        case .maintenance: return "wrench.and.screwdriver.fill"
        }
    }
}

// MARK: - SystemView

struct SystemView: View {

    @EnvironmentObject var lm: LanguageManager
    @StateObject private var vm = SystemViewModel()
    @State private var section: SystemSection = .monitor

    var body: some View {
        VStack(spacing: 0) {
            Picker("", selection: $section) {
                ForEach(SystemSection.allCases) { item in
                    Label(lm[item.titleKey], systemImage: item.icon).tag(item)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(.horizontal, 20)
            .padding(.vertical, 12)

            Divider()

            Group {
                switch section {
                case .monitor:     monitor
                case .processes:   processList
                case .startup:     startupItems
                case .maintenance: maintenance
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear {
            vm.startMonitoring()
            if vm.launchItems.isEmpty { vm.loadLaunchItems() }
        }
        .onDisappear { vm.stopMonitoring() }
    }

    // MARK: - Monitor

    private var monitor: some View {
        ScrollView {
            VStack(spacing: 18) {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 230), spacing: 16)], spacing: 16) {
                    GaugeCard(
                        title: lm[.sysCPU],
                        icon: "cpu",
                        color: .blue,
                        fraction: vm.stats.cpuUsage,
                        primary: String(format: "%.0f%%", vm.stats.cpuUsage * 100),
                        secondary: String(format: "user %.0f%% · sys %.0f%%",
                                          vm.stats.cpuUser * 100, vm.stats.cpuSystem * 100)
                    )
                    GaugeCard(
                        title: lm[.sysMemory],
                        icon: "memorychip",
                        color: .green,
                        fraction: vm.stats.memoryFraction,
                        primary: fmt(vm.stats.memoryUsed),
                        secondary: "\(lm[.sysPressure]) \(Int(vm.stats.memoryPressure * 100))% · \(fmt(vm.stats.memoryTotal))"
                    )
                    GaugeCard(
                        title: lm[.sysDisk],
                        icon: "internaldrive",
                        color: .purple,
                        fraction: vm.stats.diskFraction,
                        primary: fmt(vm.stats.diskTotal - vm.stats.diskFree),
                        secondary: "\(fmt(vm.stats.diskFree)) \(lm[.diskFree].replacingOccurrences(of: ": %@", with: ""))"
                    )
                    GaugeCard(
                        title: lm[.sysSwap],
                        icon: "arrow.left.arrow.right.square",
                        color: .orange,
                        fraction: vm.stats.swapTotal > 0
                            ? Double(vm.stats.swapUsed) / Double(vm.stats.swapTotal) : 0,
                        primary: fmt(vm.stats.swapUsed),
                        secondary: vm.stats.swapTotal > 0 ? fmt(vm.stats.swapTotal) : "—"
                    )
                }

                // ── Memory breakdown ─────────────────────────────────────
                VStack(alignment: .leading, spacing: 10) {
                    Text(lm[.sysMemory]).font(.headline)
                    MemoryBar(stats: vm.stats)
                    HStack(spacing: 18) {
                        Legend(color: .blue,   label: lm[.sysAppMemory],  value: fmt(vm.stats.memoryApp))
                        Legend(color: .orange, label: lm[.sysWired],      value: fmt(vm.stats.memoryWired))
                        Legend(color: .purple, label: lm[.sysCompressed], value: fmt(vm.stats.memoryCompressed))
                        Spacer()
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))

                // ── Facts ────────────────────────────────────────────────
                HStack(spacing: 14) {
                    FactTile(label: lm[.sysUptime], value: vm.stats.uptimeFormatted)
                    FactTile(label: lm[.sysLoad],
                             value: vm.stats.loadAverage.map { String(format: "%.2f", $0) }
                                                        .joined(separator: "  "))
                    FactTile(label: lm[.sysProcessCount], value: "\(vm.stats.processCount)")
                }
            }
            .padding(20)
        }
    }

    // MARK: - Processes

    private var processList: some View {
        VStack(spacing: 0) {
            HStack {
                Toggle(lm[.sysOnlyApps], isOn: $vm.showAppsOnly)
                    .toggleStyle(.switch)
                    .controlSize(.mini)
                Spacer()
                Text("\(vm.visibleProcesses.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 9)

            Divider()

            if vm.visibleProcesses.isEmpty {
                Text(lm[.sysNoProcesses])
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(vm.visibleProcesses) { process in
                    HStack(spacing: 10) {
                        if let icon = process.icon {
                            Image(nsImage: icon).resizable().frame(width: 20, height: 20)
                        } else {
                            Image(systemName: "gearshape")
                                .foregroundStyle(.tertiary)
                                .frame(width: 20)
                        }
                        VStack(alignment: .leading, spacing: 0) {
                            Text(process.name).font(.callout).lineLimit(1)
                            Text("PID \(process.id)").font(.caption2).foregroundStyle(.tertiary)
                        }
                        Spacer()
                        Text(String(format: "%.1f%%", process.cpuPercent))
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(process.cpuPercent > 50 ? .red : .secondary)
                            .frame(width: 56, alignment: .trailing)
                        Text(process.memoryFormatted)
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                            .frame(width: 76, alignment: .trailing)
                        Menu {
                            Button(lm[.sysQuit]) { vm.quit(process) }
                            Button(lm[.sysForceQuit], role: .destructive) { vm.forceQuit(process) }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                        .menuStyle(.borderlessButton)
                        .frame(width: 26)
                    }
                    .padding(.vertical, 2)
                }
                .listStyle(.inset)
            }
        }
    }

    // MARK: - Start-up items

    private var startupItems: some View {
        Group {
            if vm.launchItems.isEmpty {
                VStack(spacing: 10) {
                    if vm.isLoadingLaunchItems { ProgressView() }
                    Text(lm[.sysNoStartup]).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(vm.launchItems) { item in
                    HStack(spacing: 10) {
                        Image(systemName: item.isOrphaned ? "exclamationmark.triangle.fill" : "bolt.fill")
                            .foregroundStyle(item.isOrphaned ? .orange
                                             : (item.isEnabled ? Color.accentColor : Color.secondary))
                            .frame(width: 20)

                        VStack(alignment: .leading, spacing: 1) {
                            Text(item.label).font(.callout).lineLimit(1)
                            Text(item.isOrphaned
                                 ? lm[.sysOrphanHint]
                                 : (item.programPath ?? item.path))
                                .font(.caption2)
                                .foregroundStyle(item.isOrphaned ? Color.orange : Color.secondary.opacity(0.7))
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }

                        Spacer()

                        Text(lm[item.scope.titleKey])
                            .font(.caption2)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(.quaternary, in: Capsule())

                        Text(item.isEnabled ? lm[.sysEnabled] : lm[.sysDisabled])
                            .font(.caption2)
                            .foregroundStyle(item.isEnabled ? .green : .secondary)
                            .frame(width: 74, alignment: .trailing)

                        if item.scope.isEditable {
                            Button(item.isEnabled ? lm[.sysDisable] : lm[.sysEnable]) {
                                vm.toggle(item)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)

                            Button(lm[.sysRemove]) { vm.remove(item) }
                                .buttonStyle(.bordered)
                                .controlSize(.small)
                                .tint(.red)
                        } else {
                            Text(lm[.sysReadOnly])
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .padding(.vertical, 3)
                }
                .listStyle(.inset)
            }
        }
    }

    // MARK: - Maintenance

    private var maintenance: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 250), spacing: 14)], spacing: 14) {
                    ForEach(MaintenanceTask.allCases) { task in
                        MaintenanceCard(
                            task: task,
                            isRunning: vm.runningTask == task,
                            isDisabled: vm.runningTask != nil
                        ) { vm.run(task) }
                    }
                }

                if !vm.outcomes.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(vm.outcomes) { outcome in
                            HStack(spacing: 8) {
                                Image(systemName: outcome.success
                                      ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .foregroundStyle(outcome.success ? .green : .orange)
                                Text(lm[outcome.task.titleKey]).font(.callout.bold())
                                Text(outcome.message)
                                    .font(.callout)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                                Spacer()
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
            }
            .padding(20)
        }
    }

    private func fmt(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }
}

// MARK: - GaugeCard

private struct GaugeCard: View {
    let title: String
    let icon: String
    let color: Color
    let fraction: Double
    let primary: String
    let secondary: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: icon).foregroundStyle(color)
                Text(title).font(.caption.bold()).foregroundStyle(.secondary)
                Spacer()
            }
            Text(primary).font(.title2.bold().monospacedDigit())
            ProgressView(value: min(max(fraction, 0), 1))
                .tint(color)
            Text(secondary)
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .lineLimit(1)
        }
        .padding(14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - MemoryBar

private struct MemoryBar: View {
    let stats: SystemStats

    var body: some View {
        GeometryReader { geo in
            let total = max(Double(stats.memoryTotal), 1)
            HStack(spacing: 1) {
                segment(.blue,   Double(stats.memoryApp) / total, geo.size.width)
                segment(.orange, Double(stats.memoryWired) / total, geo.size.width)
                segment(.purple, Double(stats.memoryCompressed) / total, geo.size.width)
                Rectangle().fill(Color(.separatorColor).opacity(0.35))
            }
            .clipShape(RoundedRectangle(cornerRadius: 5))
        }
        .frame(height: 16)
    }

    private func segment(_ color: Color, _ fraction: Double, _ width: CGFloat) -> some View {
        Rectangle()
            .fill(color)
            .frame(width: max(0, width * CGFloat(min(fraction, 1))))
    }
}

// MARK: - Legend / FactTile

private struct Legend: View {
    let color: Color
    let label: String
    let value: String

    var body: some View {
        HStack(spacing: 5) {
            RoundedRectangle(cornerRadius: 2).fill(color).frame(width: 9, height: 9)
            Text(label).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.caption.monospacedDigit())
        }
    }
}

private struct FactTile: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.callout.monospacedDigit().bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - MaintenanceCard

private struct MaintenanceCard: View {
    @EnvironmentObject var lm: LanguageManager
    let task: MaintenanceTask
    let isRunning: Bool
    let isDisabled: Bool
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 7) {
                Image(systemName: task.icon)
                    .font(.system(size: 15))
                    .foregroundStyle(task.isDisruptive ? Color.orange : Color.accentColor)
                    .frame(width: 22)
                Text(lm[task.titleKey]).font(.callout.bold())
                Spacer()
                if task.requiresAdmin {
                    Text(lm[.sysAdminBadge])
                        .font(.caption2)
                        .padding(.horizontal, 5).padding(.vertical, 1)
                        .background(.quaternary, in: Capsule())
                }
            }

            Text(lm[task.descKey])
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: action) {
                if isRunning {
                    HStack(spacing: 6) {
                        ProgressView().scaleEffect(0.5).frame(width: 12, height: 12)
                        Text(lm[.sysRunningTask])
                    }
                } else {
                    Text(lm[.sysRun])
                }
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(isDisabled)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}
