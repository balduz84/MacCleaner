import SwiftUI

// MARK: - DiskSpaceBarView

struct DiskSpaceBarView: View {
    @EnvironmentObject var lm: LanguageManager
    let total: Int64
    let free: Int64
    let toFree: Int64
    /// Opens the Storage tab: the used space is mostly things no cleaner
    /// should touch, and this is where the app explains what they are.
    var onShowStorage: (() -> Void)? = nil

    private var used: Int64 { total - free }
    private var usedFraction: Double { total > 0 ? Double(used) / Double(total) : 0 }
    private var toFreeFraction: Double { total > 0 ? Double(min(toFree, used)) / Double(total) : 0 }

    /// Bar and legend share the colour, which turns red when the disk is
    /// nearly full.
    private var usedColor: Color { usedFraction > 0.85 ? .red : .accentColor }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(lm[.sideDiskPrimary])
                .font(.caption)
                .foregroundStyle(.secondary)

            // Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.separatorColor).opacity(0.3))

                    Capsule()
                        .fill(usedColor)
                        .frame(width: geo.size.width * usedFraction)

                    // The part of "used" that the current selection would free.
                    if toFreeFraction > 0 {
                        Rectangle()
                            .fill(Color.green)
                            .frame(width: geo.size.width * toFreeFraction)
                            .offset(x: geo.size.width * (usedFraction - toFreeFraction))
                    }
                }
                .clipShape(Capsule())
            }
            .frame(height: 8)

            // One legend entry per line: side by side they did not fit the
            // sidebar and were truncated.
            VStack(alignment: .leading, spacing: 3) {
                legendRow(color: usedColor,
                          label: String(format: lm[.diskUsed], fmt(used)))
                if toFree > 0 {
                    legendRow(color: .green,
                              label: String(format: lm[.diskToFree], fmt(toFree)))
                }
                legendRow(color: Color(.separatorColor),
                          label: String(format: lm[.diskFree], fmt(free)))
            }
            .font(.caption)

            if let onShowStorage {
                Button(action: onShowStorage) {
                    Label(lm[.sideWhatUsesSpace], systemImage: "chart.pie")
                }
                .buttonStyle(.link)
                .font(.caption)
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
    }

    private func fmt(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }

    private func legendRow(color: Color, label: String) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 7, height: 7)
            Text(label)
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .lineLimit(1)
        }
    }
}
