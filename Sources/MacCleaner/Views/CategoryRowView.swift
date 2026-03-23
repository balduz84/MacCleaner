import SwiftUI

// MARK: - CategoryRowView

struct CategoryRowView: View {
    @EnvironmentObject var lm: LanguageManager
    let category: CleanCategory
    let totalBytes: Int64
    let selectedBytes: Int64
    let isAllSelected: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: category.icon)
                .foregroundStyle(categoryColor)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {
                Text(category.localizedName(lm: lm))
                    .font(.body)
                Text(ByteCountFormatter.string(fromByteCount: totalBytes, countStyle: .file))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if !isAllSelected {
                Image(systemName: "minus.circle.fill")
                    .foregroundStyle(.orange)
                    .font(.caption)
            }
        }
        .padding(.vertical, 2)
    }

    private var categoryColor: Color {
        switch category.color {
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
