import SwiftUI

// MARK: - SelectionCheckbox

/// The one checkbox used by the sidebar, the list header and every row, so a
/// category, the whole list and a single item look and behave the same way.
struct SelectionCheckbox: View {
    let state: SelectionState
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(state == .none ? Color.secondary : Color.accentColor)
                .frame(width: 18, height: 18)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var symbol: String {
        switch state {
        case .none: return "square"
        case .some: return "minus.square.fill"
        case .all:  return "checkmark.square.fill"
        }
    }
}

// MARK: - CategoryIcon

/// Category symbol on a tinted rounded square, as in System Settings.
struct CategoryIcon: View {
    let symbol: String
    let tint: Color
    var size: CGFloat = 24

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
            .fill(tint.gradient)
            .frame(width: size, height: size)
            .overlay(
                Image(systemName: symbol)
                    .font(.system(size: size * 0.5, weight: .semibold))
                    .foregroundStyle(.white)
            )
    }
}

// MARK: - SidebarRowView

/// A sidebar entry: "All files" or one category, with its size and a
/// checkbox that selects or clears everything it contains.
struct SidebarRowView: View {
    @EnvironmentObject var lm: LanguageManager
    let icon: String
    let tint: Color
    let title: String
    let totalBytes: Int64
    let selectedBytes: Int64
    let selection: SelectionState
    /// Everything inside is unreadable without Full Disk Access.
    var isLocked: Bool = false
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            CategoryIcon(symbol: icon, tint: tint)

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            if isLocked {
                Image(systemName: "lock.fill")
                    .foregroundStyle(.orange)
                    .frame(width: 18)
                    .help(lm[.permSubtitle])
            } else {
                SelectionCheckbox(state: selection, action: onToggle)
            }
        }
        .padding(.vertical, 3)
    }

    /// Total size, or "selected of total" when only part is checked.
    private var subtitle: String {
        if isLocked { return lm[.failPermission] }
        let total = ByteCountFormatter.string(fromByteCount: totalBytes, countStyle: .file)
        guard selection == .some else { return total }
        let selected = ByteCountFormatter.string(fromByteCount: selectedBytes, countStyle: .file)
        return String(format: lm[.sideSelectedOfFmt], selected, total)
    }
}

// MARK: - CleanCategory colour

extension CleanCategory {
    var tint: Color {
        switch color {
        case "blue":    return .blue
        case "purple":  return .purple
        case "indigo":  return .indigo
        case "teal":    return .teal
        case "orange":  return .orange
        case "green":   return .green
        case "yellow":  return .yellow
        case "gray":    return .gray
        case "red":     return .red
        case "cyan":    return .cyan
        case "mint":    return .mint
        case "brown":   return .brown
        case "pink":    return .pink
        default:        return .accentColor
        }
    }
}
