import SwiftUI

// MARK: - SettingsView

struct SettingsView: View {
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {

                Text(lm[.settTitle])
                    .font(.largeTitle.bold())

                // ── Language ───────────────────────────────────────────────
                VStack(alignment: .leading, spacing: 12) {
                    Label(lm[.settLanguageSection], systemImage: "globe")
                        .font(.headline)

                    Text(lm[.settLanguageDesc])
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    VStack(spacing: 0) {
                        ForEach(AppLanguage.allCases) { lang in
                            LanguageRow(
                                lang: lang,
                                isSelected: lm.language == lang
                            ) {
                                lm.language = lang
                            }
                            if lang != AppLanguage.allCases.last {
                                Divider().padding(.leading, 46)
                            }
                        }
                    }
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
                .padding(18)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))

                Spacer()
            }
            .padding(28)
            .frame(maxWidth: .infinity, alignment: .leading)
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
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(isSelected ? Color.accentColor.opacity(0.08) : Color.clear)
    }
}
