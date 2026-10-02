import SwiftUI

// MARK: - SortOrder

enum ItemSortOrder: CaseIterable {
    case sizeDesc, sizeAsc, nameAsc, nameDesc, lastUsed

    var titleKey: LKey {
        switch self {
        case .sizeDesc: return .sortSizeDesc
        case .sizeAsc:  return .sortSizeAsc
        case .nameAsc:  return .sortNameAsc
        case .nameDesc: return .sortNameDesc
        case .lastUsed: return .sortLastUsed
        }
    }
}

// MARK: - ItemsListView

struct ItemsListView: View {
    @EnvironmentObject var lm: LanguageManager
    let items: [CleanableItem]
    let selectedCategory: CleanCategory?
    let selection: SelectionState
    let onToggle: (UUID) -> Void
    let onToggleAll: () -> Void
    let onExclude: (UUID) -> Void

    @State private var searchText: String = ""
    @State private var sortOrder: ItemSortOrder = .sizeDesc

    /// Categories whose items carry a meaningful date.
    private static let datedCategories: Set<CleanCategory> = [
        .unusedApps, .downloads, .largeFiles, .duplicates,
        .nodeModules, .buildArtifacts, .gitWorktrees, .tempFiles,
    ]

    private var sortOrders: [ItemSortOrder] {
        let dated = selectedCategory.map { Self.datedCategories.contains($0) }
            ?? items.contains { $0.lastUsedDate != nil }
        return dated ? ItemSortOrder.allCases : ItemSortOrder.allCases.filter { $0 != .lastUsed }
    }

    // Filtered + sorted items derived from parent list
    private var displayedItems: [CleanableItem] {
        var result = items
        if !searchText.isEmpty {
            result = result.filter {
                $0.displayName.localizedCaseInsensitiveContains(searchText) ||
                $0.path.localizedCaseInsensitiveContains(searchText)
            }
        }
        switch sortOrder {
        case .sizeDesc:  result.sort { $0.sizeBytes > $1.sizeBytes }
        case .sizeAsc:   result.sort { $0.sizeBytes < $1.sizeBytes }
        case .nameAsc:   result.sort { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending }
        case .nameDesc:  result.sort { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedDescending }
        case .lastUsed:  result.sort { ($0.lastUsedDate ?? .distantPast) < ($1.lastUsedDate ?? .distantPast) }
        }
        return result
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            if items.count > 3 {
                filterBar
            }

            Divider()

            if displayedItems.isEmpty {
                emptyState
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(displayedItems) { item in
                            CleanItemRowView(item: item,
                                             onToggle: { onToggle(item.id) },
                                             onExclude: { onExclude(item.id) })
                            Divider()
                                .padding(.leading, CleanItemRowView.textInset)
                        }
                    }
                }
            }
        }
        .onChange(of: selectedCategory) {
            if !sortOrders.contains(sortOrder) { sortOrder = .sizeDesc }
        }
    }

    // ── Header ────────────────────────────────────────────────────────────

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(selectedCategory?.localizedName(lm: lm) ?? lm[.sideAllFiles])
                    .font(.title2.bold())
                Text("\(String(format: lm[items.count == 1 ? .itemElementsOne : .itemElements], items.count)) · \(String(format: lm[.itemFound], fmt(items.deduplicatedBytes)))")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button(selection == .all ? lm[.itemDeselectAll] : lm[.itemSelectAll],
                   action: onToggleAll)
                .disabled(items.isEmpty)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 12)
    }

    // ── Search + sort ─────────────────────────────────────────────────────

    private var filterBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField(lm[.searchPlaceholder], text: $searchText)
                    .textFieldStyle(.plain)
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.tertiary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 7))
            .frame(maxWidth: 280)

            Spacer()

            Picker(selection: $sortOrder) {
                ForEach(sortOrders, id: \.self) { order in
                    Text(lm[order.titleKey]).tag(order)
                }
            } label: {
                Image(systemName: "arrow.up.arrow.down")
            }
            .pickerStyle(.menu)
            .fixedSize()
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
    }

    // ── Empty state ───────────────────────────────────────────────────────

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: searchText.isEmpty ? "checkmark.circle" : "magnifyingglass")
                .font(.system(size: 32))
                .foregroundStyle(.tertiary)
            Text(searchText.isEmpty ? lm[.sideNoData]
                                    : String(format: lm[.searchNoResultsFmt], searchText))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func fmt(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }
}

// MARK: - CleanItemRowView

struct CleanItemRowView: View {
    @EnvironmentObject var lm: LanguageManager
    let item: CleanableItem
    let onToggle: () -> Void
    let onExclude: () -> Void

    private static let iconSize: CGFloat = 28
    private static let horizontalPadding: CGFloat = 16
    private static let spacing: CGFloat = 12
    /// Where the text column starts, so the row separators line up with it.
    static let textInset = horizontalPadding + 18 + spacing + iconSize + spacing

    private static let home = FileManager.default.homeDirectoryForCurrentUser.path

    var body: some View {
        HStack(spacing: Self.spacing) {
            if item.permissionDenied {
                Image(systemName: "lock.fill")
                    .foregroundStyle(.orange)
                    .frame(width: 18)
                    .help(lm[.permSubtitle])
            } else {
                SelectionCheckbox(state: item.isSelected ? .all : .none, action: onToggle)
            }

            icon

            VStack(alignment: .leading, spacing: 3) {
                Text(item.displayName)
                    .lineLimit(1)
                    .truncationMode(.middle)
                details
            }

            Spacer(minLength: 12)

            Text(item.sizeFormatted)
                .font(.callout.monospacedDigit())
                .foregroundStyle(item.isSelected ? .primary : .secondary)
        }
        .padding(.horizontal, Self.horizontalPadding)
        .padding(.vertical, 8)
        .background(item.isSelected ? Color.accentColor.opacity(0.06) : Color.clear)
        .contentShape(Rectangle())
        .onTapGesture { if !item.permissionDenied { onToggle() } }
        .opacity(item.permissionDenied ? 0.6 : 1.0)
        .contextMenu {
            Button(lm[.itemRevealInFinder]) {
                NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: item.path)])
            }
            Button(lm[.itemExclude], action: onExclude)
        }
    }

    /// App icon when there is one, otherwise the category tile. Items to
    /// review before deleting carry the same orange badge everywhere.
    private var icon: some View {
        ZStack(alignment: .bottomTrailing) {
            if let appIcon = item.appIcon {
                Image(nsImage: appIcon)
                    .resizable()
                    .interpolation(.high)
            } else {
                CategoryIcon(symbol: item.category.icon, tint: item.category.tint, size: Self.iconSize)
            }

            if !item.isSafe {
                Image(systemName: "exclamationmark.circle.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(.white, .orange)
                    .background(Circle().fill(Color(.windowBackgroundColor)).padding(-1))
                    .offset(x: 4, y: 4)
            }
        }
        .frame(width: Self.iconSize, height: Self.iconSize)
        .help(item.isSafe ? lm[.itemSafeHelp] : lm[.itemReviewHelp])
    }

    private var details: some View {
        HStack(spacing: 6) {
            Text(displayPath)
                .lineLimit(1)
                .truncationMode(.middle)

            if let lastUsed = item.lastUsedFormatted {
                separator
                Label(lastUsed, systemImage: "clock")
                    .lineLimit(1)
            } else if item.category == .unusedApps {
                separator
                Text(lm[.itemNeverOpened])
                    .foregroundStyle(.orange)
            }

            if let version = item.appVersion {
                separator
                Text("v\(version)")
            }

            // Items such as an app's localisations cover several paths.
            if !item.additionalPaths.isEmpty {
                separator
                Text("+\(item.additionalPaths.count)")
                    .help(item.additionalPaths.joined(separator: "\n"))
            }
        }
        .font(.caption)
        .foregroundStyle(.secondary)
    }

    private var separator: some View {
        Text("·").foregroundStyle(.tertiary)
    }

    private var displayPath: String {
        item.path.hasPrefix(Self.home) ? "~" + item.path.dropFirst(Self.home.count) : item.path
    }
}
