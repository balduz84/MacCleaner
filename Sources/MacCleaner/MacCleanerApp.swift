import SwiftUI

@main
struct MacCleanerApp: App {

    @ObservedObject private var lm = LanguageManager.shared

    var body: some Scene {
        // ── Main window ───────────────────────────────────────────────────
        WindowGroup {
            ContentView()
                .environmentObject(lm)
                .frame(minWidth: 860, minHeight: 600)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified)
        .commands {
            CommandGroup(replacing: .newItem) {}

            // Replace the default "About" menu item
            CommandGroup(replacing: .appInfo) {
                Button("About MacCleaner") {
                    AboutWindowController.shared.show()
                }
            }
        }
    }
}

// MARK: - AboutWindowController

/// Gestisce la finestra About tramite AppKit, così non dipende dallo
/// state della WindowGroup principale ed è apribile dal menu.
final class AboutWindowController: NSObject, NSWindowDelegate {
    static let shared = AboutWindowController()
    private var window: NSWindow?
    private override init() {}

    func show() {
        if let w = window {
            w.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let hosting = NSHostingController(rootView: AboutView())
        hosting.view.setFrameSize(hosting.view.fittingSize)

        let w = NSWindow(contentViewController: hosting)
        w.title            = "About MacCleaner"
        w.styleMask        = [.titled, .closable]
        w.isReleasedWhenClosed = false
        w.delegate         = self
        w.center()
        w.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        self.window = w
    }

    func windowWillClose(_ notification: Notification) {
        window = nil
    }
}
