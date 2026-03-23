import SwiftUI

// MARK: - DiskSpaceBarView

struct DiskSpaceBarView: View {
    @EnvironmentObject var lm: LanguageManager
    let total: Int64
    let free: Int64
    let toFree: Int64

    private var used: Int64 { total - free }
    private var usedFraction: Double { total > 0 ? Double(used) / Double(total) : 0 }
    private var toFreeFraction: Double { total > 0 ? Double(min(toFree, used)) / Double(total) : 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(lm[.sideDiskPrimary])
                .font(.caption)
                .foregroundStyle(.secondary)

            // Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // background
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(.separatorColor).opacity(0.3))
                        .frame(height: 10)

                    // used
                    RoundedRectangle(cornerRadius: 4)
                        .fill(usedFraction > 0.85 ? Color.red : Color.accentColor)
                        .frame(width: geo.size.width * usedFraction, height: 10)

                    // to free
                    if toFreeFraction > 0 {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.green.opacity(0.9))
                            .frame(width: geo.size.width * toFreeFraction, height: 10)
                            .offset(x: geo.size.width * (usedFraction - toFreeFraction))
                    }
                }
            }
            .frame(height: 10)

            // Legend
            HStack {
                legendDot(color: .accentColor,
                          label: String(format: lm[.diskUsed], fmt(used)))
                if toFree > 0 {
                    legendDot(color: .green,
                              label: String(format: lm[.diskToFree], fmt(toFree)))
                }
                Spacer()
                legendDot(color: Color(.separatorColor),
                          label: String(format: lm[.diskFree], fmt(free)))
            }
            .font(.caption2)
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
    }

    private func fmt(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 7, height: 7)
            Text(label)
                .foregroundStyle(.secondary)
        }
    }
}
