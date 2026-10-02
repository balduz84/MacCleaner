import Foundation

// Entry point. `--scan` produces a headless report and exits; anything else
// starts the SwiftUI application.
if CLI.shouldRun(CommandLine.arguments) {
    Task {
        await CLI.run(CommandLine.arguments)
        exit(0)
    }
    // The scanners load application icons on the main actor, so the main queue
    // has to keep running instead of being blocked while the task works.
    dispatchMain()
}

MacCleanerApp.main()
