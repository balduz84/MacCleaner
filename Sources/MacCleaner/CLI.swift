import Foundation

// MARK: - CLI
//
// Headless entry point, modelled on mac-cleaner-cli's `scan` command:
//
//   MacCleaner --scan            human-readable report
//   MacCleaner --scan --json     machine-readable report
//   MacCleaner --scan --verbose  include every item path
//   MacCleaner --scan --all      run every scanner, ignoring the Settings toggles
//   MacCleaner --scan --only=duplicates,large-files
//
// It only ever reports. Nothing is deleted from the command line.

enum CLI {

    static func shouldRun(_ arguments: [String]) -> Bool {
        arguments.contains("--scan")
    }

    static func run(_ arguments: [String]) async {
        let json = arguments.contains("--json")
        let verbose = arguments.contains("--verbose")
        var options = AppSettings.shared.snapshot()

        // --only=catalog,duplicates… restricts the run to named scanners.
        let only: Set<String>? = arguments
            .first(where: { $0.hasPrefix("--only=") })
            .map { Set($0.dropFirst("--only=".count).components(separatedBy: ",")) }
        func wanted(_ name: String) -> Bool { only?.contains(name) ?? true }

        // --all ignores the Settings toggles and runs every scanner.
        let all = arguments.contains("--all")
        options.scanLanguageFiles = (all || options.scanLanguageFiles) && wanted("language-files")
        options.scanNodeModules   = (all || options.scanNodeModules)   && wanted("node-modules")
        options.scanBuildArtifacts = (all || options.scanBuildArtifacts) && wanted("build-artifacts")
        options.scanGitWorktrees  = (all || options.scanGitWorktrees)  && wanted("git-worktrees")
        options.scanLargeFiles    = (all || options.scanLargeFiles)    && wanted("large-files")
        options.scanTempFiles     = (all || options.scanTempFiles)     && wanted("temp-files")
        options.scanDuplicates    = (all || options.scanDuplicates)    && wanted("duplicates")

        if !json { FileHandle.standardError.write(Data("Scanning…\n".utf8)) }

        var items: [CleanableItem] = []
        if wanted("catalog") {
            items += await CleanerService.shared.scan(items: CleanerService.shared.makeCatalog())
        }
        let extras: Set<String>? = only.map { requested in
            Set(ScanCoordinator.extraJobNames.keys.filter { requested.contains($0) })
        }
        items += await ScanCoordinator.runDynamicScanners(options: options, extras: extras)

        items = SafetyGuard.shared.filter(items).filter(\.exists)

        json ? printJSON(items, verbose: verbose) : printReport(items, verbose: verbose)
    }

    // MARK: Output

    private static func printReport(_ items: [CleanableItem], verbose: Bool) {
        let byCategory = Dictionary(grouping: items, by: \.category)
        var total: Int64 = 0

        print("")
        print(pad("CATEGORY", 26) + pad("ITEMS", 8) + "SIZE")
        print(String(repeating: "─", count: 52))

        for category in CleanCategory.allCases {
            guard let group = byCategory[category], !group.isEmpty else { continue }
            let bytes = group.reduce(Int64(0)) { $0 + $1.sizeBytes }
            total += bytes
            print(pad(category.rawValue, 26) + pad("\(group.count)", 8) + format(bytes))

            if verbose {
                for item in group.sorted(by: { $0.sizeBytes > $1.sizeBytes }) {
                    print("    \(pad(format(item.sizeBytes), 12))\(item.path)")
                    for extra in item.additionalPaths {
                        print("    \(pad("", 12))\(extra)")
                    }
                }
            }
        }

        print(String(repeating: "─", count: 52))
        print(pad("TOTAL", 34) + format(total))
        print("")
    }

    private static func printJSON(_ items: [CleanableItem], verbose: Bool) {
        let byCategory = Dictionary(grouping: items, by: \.category)
        var categories: [[String: Any]] = []

        for category in CleanCategory.allCases {
            guard let group = byCategory[category], !group.isEmpty else { continue }
            var entry: [String: Any] = [
                "category": category.rawValue,
                "count": group.count,
                "bytes": group.reduce(Int64(0)) { $0 + $1.sizeBytes },
                "safe": group.allSatisfy(\.isSafe),
            ]
            if verbose {
                entry["items"] = group.map { item -> [String: Any] in
                    var row: [String: Any] = ["name": item.displayName, "path": item.path,
                                              "bytes": item.sizeBytes, "safe": item.isSafe]
                    if !item.additionalPaths.isEmpty { row["additionalPaths"] = item.additionalPaths }
                    return row
                }
            }
            categories.append(entry)
        }

        let payload: [String: Any] = [
            "totalBytes": items.reduce(Int64(0)) { $0 + $1.sizeBytes },
            "itemCount": items.count,
            "categories": categories,
        ]
        guard let data = try? JSONSerialization.data(
            withJSONObject: payload, options: [.prettyPrinted, .sortedKeys]),
              let text = String(data: data, encoding: .utf8) else { return }
        print(text)
    }

    private static func pad(_ text: String, _ width: Int) -> String {
        text.count >= width ? text + " " : text + String(repeating: " ", count: width - text.count)
    }

    private static func format(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }
}
