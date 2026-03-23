import SwiftUI

// MARK: - AppTab

enum AppTab: String, CaseIterable, Hashable {
    case clean    = "clean"
    case analyze  = "analyze"
    case storage  = "storage"
    case settings = "settings"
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
                    SidebarView(vm: vm)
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

            case .settings:
                SettingsView()
                    .toolbar {
                        ToolbarItem(placement: .principal) { tabPicker }
                    }
            }
        }
        .navigationTitle("Mac Cleaner")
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
            Label(lm[.tabSettings], systemImage: "gearshape.fill")
                .tag(AppTab.settings)
        }
        .pickerStyle(.segmented)
        .frame(width: 380)
    }

    // ── Toolbar buttons (Clean tab only) ─────────────────────────────────

    @ViewBuilder
    private var toolbarButtons: some View {
        switch vm.state {
        case .idle, .error:
            Button {
                vm.scan()
            } label: {
                Label(lm[.btnScan], systemImage: "magnifyingglass")
            }
            .buttonStyle(.borderedProminent)

        case .scanning:
            ProgressView()
                .scaleEffect(0.7)
            Text(lm[.statusScanning])
                .foregroundStyle(.secondary)

        case .ready:
            Button {
                vm.scan()
            } label: {
                Label(lm[.btnRescan], systemImage: "arrow.clockwise")
            }

            Button {
                vm.clean()
            } label: {
                Label(String(format: lm[.btnCleanFmt],
                             ByteCountFormatter.string(fromByteCount: vm.selectedBytes, countStyle: .file)),
                      systemImage: "trash.fill")
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
            .disabled(vm.selectedBytes == 0)

        case .cleaning:
            ProgressView(value: vm.progress.fraction)
                .frame(width: 120)
            Text(lm[.statusCleaning])
                .foregroundStyle(.secondary)

        case .done:
            Button {
                vm.resetToReady()
            } label: {
                Label(lm[.btnRescan], systemImage: "arrow.clockwise")
            }
        }
    }
}

// MARK: - Sidebar

struct SidebarView: View {
    @EnvironmentObject var lm: LanguageManager
    @ObservedObject var vm: CleanerViewModel

    var body: some View {
        List(selection: $vm.selectedCategory) {
            // Disco
            DiskSpaceBarView(
                total: vm.diskTotal,
                free: vm.diskFree,
                toFree: vm.selectedBytes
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
                    // ── "All Files" row ──────────────────────────────────────
                    HStack(spacing: 10) {
                        Image(systemName: "square.grid.2x2.fill")
                            .foregroundStyle(Color.accentColor)
                            .frame(width: 20)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(lm[.sideAllFiles])
                                .font(.body)
                            Text(ByteCountFormatter.string(
                                    fromByteCount: vm.totalFoundBytes, countStyle: .file))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    .padding(.vertical, 2)
                    .contentShape(Rectangle())
                    .onTapGesture { vm.selectedCategory = nil }
                    .tag(CleanCategory?.none)

                    // ── One row per category ─────────────────────────────────
                    ForEach(CleanCategory.allCases) { cat in
                        if let catItems = vm.itemsByCategory[cat], catItems.contains(where: \.exists) {
                            CategoryRowView(
                                category: cat,
                                totalBytes: vm.categoryBytes(cat),
                                selectedBytes: vm.categorySelectedBytes(cat),
                                isAllSelected: vm.isAllSelected(cat)
                            )
                            .contentShape(Rectangle())
                            .onTapGesture { vm.selectedCategory = cat }
                            .tag(Optional(cat))
                        }
                    }
                }
            }
        }
        .listStyle(.sidebar)
        .frame(minWidth: 240)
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
                    itemListOrCategory
                }

            case .done:
                itemListOrCategory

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

    @ViewBuilder
    private var itemListOrCategory: some View {
        let displayItems: [CleanableItem] = {
            if let cat = vm.selectedCategory {
                return vm.items.filter { $0.category == cat && $0.exists }
            }
            return vm.items.filter(\.exists)
        }()

        if case .done(let freed, let skipped) = vm.state {
            DoneView(bytesFreed: freed, skippedItems: skipped) { vm.resetToReady() }
        } else {
            ItemsListView(
                items: displayItems,
                selectedCategory: vm.selectedCategory,
                onToggle: { vm.toggleSelection(itemID: $0) },
                onSelectAll: { cat, val in
                    if let cat { vm.selectAll(in: cat, value: val) }
                    else { vm.selectAllCategories(value: val) }
                }
            )
        }
    }
}

// MARK: - AppState equatable helper is in CleanerViewModel.swift
