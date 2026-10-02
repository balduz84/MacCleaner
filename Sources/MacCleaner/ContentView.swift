import SwiftUI

// MARK: - AppTab

enum AppTab: String, CaseIterable, Hashable {
    case clean       = "clean"
    case analyze     = "analyze"
    case storage     = "storage"
    case uninstaller = "uninstaller"
    case system      = "system"
    case settings    = "settings"
}

// MARK: - AnalyzeRequest

struct AnalyzeRequest: Equatable {
    var paths: [String]
    var title: String
    var token: UUID = UUID()   // force re-trigger even for same paths
}

// MARK: - ContentView

struct ContentView: View {

    @EnvironmentObject var lm: LanguageManager
    @StateObject private var vm = CleanerViewModel()
    @State private var activeTab: AppTab = .clean
    @State private var analyzeRequest: AnalyzeRequest? = nil

    var body: some View {
        Group {
            switch activeTab {
            case .clean:
                NavigationSplitView {
                    SidebarView(vm: vm) { activeTab = .storage }
                } detail: {
                    DetailView(vm: vm)
                }
                .toolbar {
                    ToolbarItem(placement: .principal) { tabPicker }
                    ToolbarItemGroup(placement: .primaryAction) { toolbarButtons }
                }

            case .analyze:
                SpaceTreeView(
                    initialPaths: analyzeRequest?.paths,
                    initialTitle: analyzeRequest?.title
                )
                .id(analyzeRequest?.token)   // force fresh StateObject when paths change
                .toolbar {
                    ToolbarItem(placement: .principal) { tabPicker }
                }

            case .storage:
                StorageView { paths, title in
                    analyzeRequest = AnalyzeRequest(paths: paths, title: title)
                    activeTab = .analyze
                }
                .toolbar {
                    ToolbarItem(placement: .principal) { tabPicker }
                }

            case .uninstaller:
                UninstallerView()
                    .toolbar {
                        ToolbarItem(placement: .principal) { tabPicker }
                    }

            case .system:
                SystemView()
                    .toolbar {
                        ToolbarItem(placement: .principal) { tabPicker }
                    }

            case .settings:
                SettingsView()
                    .toolbar {
                        ToolbarItem(placement: .principal) { tabPicker }
                    }
            }
        }
        .navigationTitle("Mac Cleaner")
        // The window title repeated the app name and took the toolbar space
        // the tab picker needs.
        .modifier(HiddenToolbarTitle())
        // Inject the shared store so StorageView and any future tab
        // can access scan results without creating their own scan.
        .environmentObject(vm as AppScanStore)
    }

    // ── Segmented picker ──────────────────────────────────────────────────

    private var tabPicker: some View {
        Picker("", selection: $activeTab) {
            Label(lm[.tabClean], systemImage: "trash.fill")
                .tag(AppTab.clean)
            Label(lm[.tabAnalyze], systemImage: "chart.bar.fill")
                .tag(AppTab.analyze)
            Label(lm[.tabStorage], systemImage: "internaldrive.fill")
                .tag(AppTab.storage)
            Label(lm[.tabApps], systemImage: "trash.square.fill")
                .tag(AppTab.uninstaller)
            Label(lm[.tabSystem], systemImage: "gauge.with.dots.needle.50percent")
                .tag(AppTab.system)
            Label(lm[.tabSettings], systemImage: "gearshape.fill")
                .tag(AppTab.settings)
        }
        .pickerStyle(.segmented)
        .labelStyle(.titleOnly)
        .fixedSize()
    }

    // ── Toolbar buttons (Clean tab only) ─────────────────────────────────
    //
    // Only scanning lives here. The Clean button is in the bar at the bottom
    // of the list: in the toolbar it ended up in the overflow menu whenever
    // the window was not wide enough.

    @ViewBuilder
    private var toolbarButtons: some View {
        switch vm.state {
        case .idle, .error:
            Button {
                vm.scan()
            } label: {
                Label(lm[.btnScan], systemImage: "magnifyingglass")
            }

        case .scanning:
            ProgressView()
                .controlSize(.small)

        case .ready, .done:
            Button {
                vm.scan()
            } label: {
                Label(lm[.btnRescan], systemImage: "arrow.clockwise")
            }
            .help(lm[.btnRescan])

        case .cleaning:
            ProgressView(value: vm.progress.fraction)
                .frame(width: 120)
        }
    }
}

// MARK: - HiddenToolbarTitle

private struct HiddenToolbarTitle: ViewModifier {
    func body(content: Content) -> some View {
        if #available(macOS 15, *) {
            content.toolbar(removing: .title)
        } else {
            content
        }
    }
}

// MARK: - Sidebar

struct SidebarView: View {
    @EnvironmentObject var lm: LanguageManager
    @ObservedObject var vm: CleanerViewModel
    var onShowStorage: (() -> Void)? = nil

    var body: some View {
        List(selection: $vm.selectedCategory) {
            // Disco
            DiskSpaceBarView(
                total: vm.diskTotal,
                free: vm.diskFree,
                toFree: vm.selectedBytes,
                onShowStorage: onShowStorage
            )
            .listRowSeparator(.hidden)
            .padding(.bottom, 8)

            if case .scanning = vm.state {
                HStack {
                    ProgressView()
                        .scaleEffect(0.8)
                    Text(lm[.sideScanning])
                        .foregroundStyle(.secondary)
                }
                .listRowSeparator(.hidden)
            } else if vm.categoriesWithData.isEmpty && vm.state != AppState.idle {
                Label(lm[.sideNoData], systemImage: "checkmark.circle")
                    .foregroundStyle(.secondary)
                    .listRowSeparator(.hidden)
            } else {
                Section(lm[.sideCategories]) {
                    SidebarRowView(
                        icon: "square.grid.2x2.fill",
                        tint: .accentColor,
                        title: lm[.sideAllFiles],
                        totalBytes: vm.totalFoundBytes,
                        selectedBytes: vm.selectedBytes,
                        selection: vm.selectionState(in: nil),
                        onToggle: { vm.toggleSelection(in: nil) }
                    )
                    .contentShape(Rectangle())
                    .onTapGesture { vm.selectedCategory = nil }
                    .tag(CleanCategory?.none)

                    ForEach(vm.categoriesWithData) { cat in
                        SidebarRowView(
                            icon: cat.icon,
                            tint: cat.tint,
                            title: cat.localizedName(lm: lm),
                            totalBytes: vm.categoryBytes(cat),
                            selectedBytes: vm.categorySelectedBytes(cat),
                            selection: vm.selectionState(in: cat),
                            isLocked: vm.isLocked(cat),
                            onToggle: { vm.toggleSelection(in: cat) }
                        )
                        .contentShape(Rectangle())
                        .onTapGesture { vm.selectedCategory = cat }
                        .tag(Optional(cat))
                    }
                }
            }
        }
        .listStyle(.sidebar)
        .navigationSplitViewColumnWidth(min: 250, ideal: 270)
    }
}
// MARK: - Detail

struct DetailView: View {
    @EnvironmentObject var lm: LanguageManager
    @ObservedObject var vm: CleanerViewModel

    var body: some View {
        Group {
            switch vm.state {
            case .idle:
                WelcomeView { vm.scan() }

            case .scanning:
                VStack(spacing: 20) {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text(lm[.sideScanning])
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            case .ready:
                VStack(spacing: 0) {
                    if vm.hasPermissionDeniedItems {
                        PermissionBannerView()
                    }
                    ItemsListView(
                        items: vm.listedItems(in: vm.selectedCategory),
                        selectedCategory: vm.selectedCategory,
                        selection: vm.selectionState(in: vm.selectedCategory),
                        onToggle: { vm.toggleSelection(itemID: $0) },
                        onToggleAll: { vm.toggleSelection(in: vm.selectedCategory) },
                        onExclude: { vm.exclude(itemID: $0) }
                    )
                    CleanActionBar(vm: vm)
                }

            case .done(let result):
                DoneView(result: result) { vm.resetToReady() }

            case .cleaning:
                CleaningProgressView(progress: vm.progress)

            case .error(let msg):
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.red)
                    Text(lm[.errorTitle])
                        .font(.title2.bold())
                    Text(msg)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button(lm[.errorRetry]) { vm.scan() }
                        .buttonStyle(.borderedProminent)
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}

// MARK: - AppState equatable helper is in CleanerViewModel.swift
