import SwiftUI

// MARK: - AboutView

struct AboutView: View {
    @ObservedObject private var lm = LanguageManager.shared

    var body: some View {
        VStack(spacing: 0) {
            // ── Header with icon ──────────────────────────────────────────
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.10, green: 0.35, blue: 0.85),
                             Color(red: 0.45, green: 0.10, blue: 0.80)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                if let icon = NSImage(named: "AppIcon") {
                    Image(nsImage: icon)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: 96, height: 96)
                        .shadow(radius: 12)
                }
            }
            .frame(height: 140)

            // ── Body ──────────────────────────────────────────────────────
            VStack(spacing: 14) {
                // Name + version
                VStack(spacing: 4) {
                    Text("MacCleaner")
                        .font(.title.bold())
                    Text("\(lm[.aboutVersion]) v\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "–")")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Divider()
                    .padding(.horizontal, 32)

                // Developer
                VStack(spacing: 6) {
                    Label("\(lm[.aboutDeveloped]) Silvio Balduzzi", systemImage: "person.fill")
                        .font(.body)

                    Link(destination: URL(string: "https://www.silviobalduzzi.com")!) {
                        Label("www.silviobalduzzi.com", systemImage: "globe")
                            .font(.callout)
                    }

                    Link(destination: URL(string: "mailto:silvio.balduzzi@gmail.com")!) {
                        Label("silvio.balduzzi@gmail.com", systemImage: "envelope.fill")
                            .font(.callout)
                    }
                }
                .foregroundStyle(.primary)

                Divider()
                    .padding(.horizontal, 32)

                // Copyright
                Text("© 2026 Silvio Balduzzi. All rights reserved.")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
            }
            .padding(.vertical, 24)
            .padding(.horizontal, 28)
        }
        .frame(width: 340)
        .background(Color(.windowBackgroundColor))
    }
}
