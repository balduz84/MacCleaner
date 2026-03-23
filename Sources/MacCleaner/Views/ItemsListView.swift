import SwiftUI

// MARK: - SortOrder

enum ItemSortOrder: String, CaseIterable {
    case sizeDesc   = "Size ↓"
    case sizeAsc    = "Size ↑"
    case nameAsc    = "Name A→Z"
    case nameDesc   = "Name Z→A"
    case lastUsed   = "Last Used"

    var icon: String {
        switch self {
        case .sizeDesc:  return "arrow.down.circle"
        case .sizeAsc:   return "arrow.up.circle"
        case .nameAsc:   return "a.circle"
        case .nameDesc:  return "z.circle"
        case .lastUsed:  return "clock"
        }
    }
}

// MARK: - ItemsListView

struct ItemsListView: View {
    @EnvironmentObject var lm: LanguageManager
    let items: [CleanableItem]
    let selectedCategory: CleanCategory?
    let onToggle: (UUID) -> Void
    let onSelectAll: (CleanCategory?, Bool) -> Void

    @State private var searchText: String = ""
    @State private var sortOrder: ItemSortOrder = .sizeDesc

    // Filtered + sorted items derived from parent list
    private var displayedItems: [CleanableItem] {
        var result = items
        // Search filter
        if !searchText.isEmpty {
            let q = searchText.lowercased()
            result = result.filter {
                $0.displayName.lowercased().contains(q) ||
                $0.path.lowercased().contains(q)
            }
        }
        // Sort
        switch sortOrder {
        case .sizeDesc:  result.sort { $0.sizeBytes > $1.sizeBytes }
        case .sizeAsc:   result.sort { $0.sizeBytes < $1.sizeBytes }
        case .nameAsc:   result.sort { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending }
        case .nameDesc:  result.sort { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedDescending }
        case .lastUsed:  result.sort { ($0.lastUsedDate ?? .distantPast) < ($1.lastUsedDate ?? .distantPast) }
        }
        return result
    }

    private var totalSelected: Int64 {
        items.filter(\.isSelected).reduce(0) { $0 + $1.sizeBytes }
    }

    private var allSelected: Bool {
        items.allSatisfy(\.isSelected)
    }

    var body: some View {
        VStack(spacing: 0) {
            // ── Header ─────────────────────────────────────────────────────
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(selectedCategory?.localizedName(lm: lm) ?? lm[.sideAllFiles])
                        .font(.title2.bold())
                    Text("\(String(format: lm[.itemElements], items.count)) · \(String(format: lm[.itemFound], fmt(items.reduce(0) { $0 + $1.sizeBytes })))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                HStack(spacing: 8) {
                    Text(String(format: lm[.itemSelected], fmt(totalSelected)))
                        .font(.callout)
                        .foregroundStyle(.secondary)

                    Button(allSelected ? lm[.itemDeselectAll] : lm[.itemSelectAll]) {
                        onSelectAll(selectedCategory, !allSelected)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)

            // ── Search + Sort bar ───────────────────────────────────────────
            if items.count > 3 {
                HStack(spacing: 8) {
                    // Search field
                    HStack(spacing: 6) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(.secondary)
                            .font(.system(size: 12))
                        TextField("Search…", text: $searchText)
                            .textFieldStyle(.plain)
                            .font(.callout)
                        if !searchText.isEmpty {
                            Button {
                                searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.tertiary)
                                    .font(.system(size: 12))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Color(.textBackgroundColor).opacity(0.6), in: RoundedRectangle(cornerRadius: 7))
                    .overlay(RoundedRectangle(cornerRadius: 7).stroke(Color(.separatorColor).opacity(0.5), lineWidth: 0.5))
                    .frame(maxWidth: 260)

                    Spacer()

                    // Sort picker
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                        Menu {
                            // Exclude "Last Used" for categories that don't have date info
                            let orders: [ItemSortOrder] = selectedCategory == .unusedApps
                                ? ItemSortOrder.allCases
                                : ItemSortOrder.allCases.filter { $0 != .lastUsed }
                            ForEach(orders, id: \.self) { order in
                                Button {
                                    sortOrder = order
                                } label: {
                                    HStack {
                                        Image(systemName: order.icon)
                                        Text(order.rawValue)
                                        if sortOrder == order {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            Text(sortOrder.rawValue)
                                .font(.callout)
                                .foregroundStyle(.secondary)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 9))
                                .foregroundStyle(.secondary)
                        }
                        .menuStyle(.borderlessButton)
                        .fixedSize()
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Color(.textBackgroundColor).opacity(0.6), in: RoundedRectangle(cornerRadius: 7))
                    .overlay(RoundedRectangle(cornerRadius: 7).stroke(Color(.separatorColor).opacity(0.5), lineWidth: 0.5))
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 8)

                // "No results" hint when search yields nothing
                if displayedItems.isEmpty && !searchText.isEmpty {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(.tertiary)
                        Text("No results for \"\(searchText)\"")
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
                }
            }

            Divider()

            // ── Items list ─────────────────────────────────────────────────
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(displayedItems) { item in
                        CleanItemRowView(item: item) {
                            onToggle(item.id)
                        }
                        Divider()
                            .padding(.leading, 52)
                    }
                }
            }
        }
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

    var body: some View {
        HStack(spacing: 14) {
            // Checkbox or lock
            Group {
                if item.permissionDenied {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(.orange)
                        .font(.system(size: 16))
                        .help(lm[.permSubtitle])
                } else {
                    Image(systemName: item.isSelected ? "checkmark.square.fill" : "square")
                        .foregroundStyle(item.isSelected ? Color.accentColor : Color.secondary)
                        .font(.system(size: 18))
                        .onTapGesture { onToggle() }
                }
            }
            .frame(width: 20)

            // App icon (unused apps) or safety shield (everything else)
            if item.category == .unusedApps, let icon = item.appIcon {
                ZStack(alignment: .bottomTrailing) {
                    Image(nsImage: icon)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: 32, height: 32)
                    // Small warning badge overlay
                    if !item.isSafe {
                        Image(systemName: "exclamationmark.circle.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(.orange)
                            .background(Circle().fill(Color(.windowBackgroundColor)).padding(-1))
                            .offset(x: 3, y: 3)
                    }
                }
                .help(item.isSafe ? "Safe to delete" : "Warning: may affect application data")
            } else {
                Image(systemName: item.isSafe ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
                    .foregroundStyle(item.isSafe ? .green : .orange)
                    .font(.system(size: 14))
                    .help(item.isSafe
                        ? "Safe to delete"
                        : "Warning: may affect application data")
            }

            // Info
            VStack(alignment: .leading, spacing: 3) {
                Text(item.displayName)
                    .font(.body)
                    .strikethrough(!item.isSelected, color: .secondary)
                    .foregroundStyle(item.isSelected ? .primary : .secondary)

                HStack(spacing: 8) {
                    Text(item.path
                        .replacingOccurrences(of: FileManager.default.homeDirectoryForCurrentUser.path, with: "~"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)

                    if let lastUsed = item.lastUsedFormatted {
                        Text("|")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                        Image(systemName: "clock")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Text(lastUsed)
                            .font(.caption)
                            .foregroundStyle(item.category == .unusedApps ? .orange : .secondary)
                    } else if item.category == .unusedApps {
                        Text("|")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                        Text(lm[.itemNeverOpened])
                            .font(.caption)
                            .foregroundStyle(.red)
                    }

                    if let version = item.appVersion {
                        Text("v\(version)")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
            }

            Spacer()

            // Dimensione
            Text(item.sizeFormatted)
                .font(.callout.monospacedDigit())
                .foregroundStyle(item.sizeBytes > 500_000_000 ? .red : .primary)
                .frame(width: 90, alignment: .trailing)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(item.isSelected ? Color.accentColor.opacity(0.04) : Color.clear)
        .contentShape(Rectangle())
        .onTapGesture { if !item.permissionDenied { onToggle() } }
        .opacity(item.permissionDenied ? 0.55 : 1.0)
    }
}
