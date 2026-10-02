import Foundation

// MARK: - ScanCoordinator

/// Runs every dynamic scanner concurrently and returns the merged result.
///
/// The scanners are independent and mostly I/O bound, so running them one after
/// another made a full scan take minutes. A task group keeps the wall-clock cost
/// close to that of the single slowest scanner.
enum ScanCoordinator {

    enum Job {
        case largeDownloads, unusedApps, orphanedData, gitTmpPacks
        case mailAttachments, orphanedLaunchAgents, codeSignClones
        case languageFiles, nodeModules, buildArtifacts, gitWorktrees, largeFiles, tempFiles, duplicates
    }

    /// Names accepted by the CLI's `--only=` flag, one per always-on scanner.
    static let extraJobNames: [String: Job] = [
        "downloads": .largeDownloads,
        "unused-apps": .unusedApps,
        "orphaned-data": .orphanedData,
        "git-tmp-packs": .gitTmpPacks,
        "mail-attachments": .mailAttachments,
        "launch-agents": .orphanedLaunchAgents,
        "code-sign-clones": .codeSignClones,
    ]

    /// - Parameter extras: which of the always-on dynamic scanners to run.
    ///   The optional ones are controlled individually through `options`.
    static func runDynamicScanners(options: ScanOptions,
                                   extras: Set<String>? = nil) async -> [CleanableItem] {
        var jobs: [Job] = []
        for (name, job) in extraJobNames where extras?.contains(name) ?? true {
            jobs.append(job)
        }
        if options.scanLanguageFiles { jobs.append(.languageFiles) }
        if options.scanNodeModules   { jobs.append(.nodeModules) }
        if options.scanBuildArtifacts { jobs.append(.buildArtifacts) }
        if options.scanGitWorktrees  { jobs.append(.gitWorktrees) }
        if options.scanLargeFiles    { jobs.append(.largeFiles) }
        if options.scanTempFiles     { jobs.append(.tempFiles) }
        if options.scanDuplicates    { jobs.append(.duplicates) }

        return await withTaskGroup(of: [CleanableItem].self) { group in
            for job in jobs {
                group.addTask { await run(job, options: options) }
            }
            var all: [CleanableItem] = []
            for await result in group { all += result }
            return all
        }
    }

    private static func run(_ job: Job, options: ScanOptions) async -> [CleanableItem] {
        let service = CleanerService.shared
        switch job {
        case .largeDownloads:       return await service.scanLargeDownloads(minBytes: options.downloadMinBytes)
        case .unusedApps:           return await service.scanUnusedApps(olderThanMonths: options.unusedAppMonths)
        case .orphanedData:         return await service.scanOrphanedAppData()
        case .gitTmpPacks:          return await service.scanGitTmpPacks()
        case .mailAttachments:      return await service.scanMailAttachments()
        case .orphanedLaunchAgents: return await service.scanOrphanedLaunchAgents()
        case .codeSignClones:       return await service.scanCodeSignClones()
        case .languageFiles:        return await service.scanLanguageFiles(options: options)
        case .nodeModules:          return await service.scanNodeModules(options: options)
        case .buildArtifacts:       return await service.scanBuildArtifacts()
        case .gitWorktrees:         return await service.scanGitWorktrees(options: options)
        case .largeFiles:           return await service.scanLargeFiles(options: options)
        case .tempFiles:            return await service.scanTempFiles()
        case .duplicates:           return await service.scanDuplicates(options: options)
        }
    }
}
