import Foundation
import AppKit
import Darwin

// MARK: - SystemMonitorService
//
// Live CPU / memory / disk figures and the process list, equivalent to
// MacOptimizer's "Console" module. Everything comes from Mach and sysctl —
// no subprocess is spawned on the refresh path except the one `ps` call that
// collects per-process CPU, which has no cheap public API.

final class SystemMonitorService {

    static let shared = SystemMonitorService()

    /// Previous CPU tick counters, needed because CPU usage is a delta.
    private var previousCPUTicks: (user: UInt64, system: UInt64, idle: UInt64, nice: UInt64)?
    private let lock = NSLock()

    private init() {}

    // MARK: - Snapshot

    func snapshot() -> SystemStats {
        var stats = SystemStats()

        let cpu = cpuUsage()
        stats.cpuUsage  = cpu.total
        stats.cpuUser   = cpu.user
        stats.cpuSystem = cpu.system

        let mem = memoryUsage()
        stats.memoryTotal      = mem.total
        stats.memoryUsed       = mem.used
        stats.memoryApp        = mem.app
        stats.memoryWired      = mem.wired
        stats.memoryCompressed = mem.compressed
        stats.memoryCached     = mem.cached

        let swap = swapUsage()
        stats.swapUsed  = swap.used
        stats.swapTotal = swap.total

        if let values = try? URL(fileURLWithPath: "/").resourceValues(
            forKeys: [.volumeTotalCapacityKey, .volumeAvailableCapacityKey]) {
            stats.diskTotal = Int64(values.volumeTotalCapacity ?? 0)
            stats.diskFree  = Int64(values.volumeAvailableCapacity ?? 0)
        }

        var loads = [Double](repeating: 0, count: 3)
        getloadavg(&loads, 3)
        stats.loadAverage = loads
        stats.uptime = ProcessInfo.processInfo.systemUptime
        stats.processCount = processCount()

        return stats
    }

    // MARK: - CPU

    /// Host-wide CPU load, computed from the delta of the Mach tick counters.
    private func cpuUsage() -> (total: Double, user: Double, system: Double) {
        var info = host_cpu_load_info()
        var count = mach_msg_type_number_t(
            MemoryLayout<host_cpu_load_info>.stride / MemoryLayout<integer_t>.stride)

        let result = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return (0, 0, 0) }

        let user   = UInt64(info.cpu_ticks.0)
        let system = UInt64(info.cpu_ticks.1)
        let idle   = UInt64(info.cpu_ticks.2)
        let nice   = UInt64(info.cpu_ticks.3)

        lock.lock()
        defer {
            previousCPUTicks = (user, system, idle, nice)
            lock.unlock()
        }

        guard let previous = previousCPUTicks else { return (0, 0, 0) }

        let dUser   = Double(user   &- previous.user)
        let dSystem = Double(system &- previous.system)
        let dIdle   = Double(idle   &- previous.idle)
        let dNice   = Double(nice   &- previous.nice)
        let total   = dUser + dSystem + dIdle + dNice
        guard total > 0 else { return (0, 0, 0) }

        return ((dUser + dSystem + dNice) / total, dUser / total, dSystem / total)
    }

    // MARK: - Memory

    private func memoryUsage() -> (total: Int64, used: Int64, app: Int64,
                                   wired: Int64, compressed: Int64, cached: Int64) {
        let total = Int64(ProcessInfo.processInfo.physicalMemory)

        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(
            MemoryLayout<vm_statistics64>.stride / MemoryLayout<integer_t>.stride)

        let result = withUnsafeMutablePointer(to: &stats) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return (total, 0, 0, 0, 0, 0) }

        let page = Int64(vm_kernel_page_size)
        let wired      = Int64(stats.wire_count) * page
        let compressed = Int64(stats.compressor_page_count) * page
        let active     = Int64(stats.active_count) * page
        let cached     = Int64(stats.external_page_count) * page
        // Activity Monitor's "Memory Used" = app + wired + compressed.
        let app  = max(0, active - cached)
        let used = app + wired + compressed

        return (total, min(used, total), app, wired, compressed, cached)
    }

    // MARK: - Swap

    private func swapUsage() -> (used: Int64, total: Int64) {
        var usage = xsw_usage()
        var size = MemoryLayout<xsw_usage>.stride
        guard sysctlbyname("vm.swapusage", &usage, &size, nil, 0) == 0 else { return (0, 0) }
        return (Int64(usage.xsu_used), Int64(usage.xsu_total))
    }

    // MARK: - Processes

    private func processCount() -> Int {
        var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_ALL, 0]
        var size = 0
        guard sysctl(&mib, 4, nil, &size, nil, 0) == 0 else { return 0 }
        return size / MemoryLayout<kinfo_proc>.stride
    }

    /// Top processes by CPU. `ps` is the only reliable public source for a
    /// per-process CPU percentage, so it is called once per refresh.
    func topProcesses(limit: Int = 40) async -> [ProcessItem] {
        let output = runPS()
        guard !output.isEmpty else { return [] }

        let runningApps = await MainActor.run {
            Dictionary(
                NSWorkspace.shared.runningApplications.map { ($0.processIdentifier, $0) },
                uniquingKeysWith: { first, _ in first }
            )
        }

        // The "=" suffixes in the format spec suppress the header row, so every
        // line is a process.
        var items: [ProcessItem] = []
        for line in output.components(separatedBy: "\n") {
            let fields = line.split(separator: " ", omittingEmptySubsequences: true)
            guard fields.count >= 4,
                  let pid = Int32(fields[0]),
                  let cpu = Double(fields[1]),
                  let rssKB = Int64(fields[2]) else { continue }

            let command = fields[3...].joined(separator: " ")
            let app = runningApps[pid]
            let name = app?.localizedName ?? (command as NSString).lastPathComponent

            items.append(ProcessItem(
                id: pid,
                name: name,
                cpuPercent: cpu,
                memoryBytes: rssKB * 1024,
                isApplication: app?.activationPolicy == .regular,
                icon: app?.icon
            ))
        }

        return Array(items.sorted { $0.cpuPercent > $1.cpuPercent }.prefix(limit))
    }

    private func runPS() -> String {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/ps")
        process.arguments = ["-axo", "pid=,pcpu=,rss=,comm="]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()
        guard (try? process.run()) != nil else { return "" }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return String(data: data, encoding: .utf8) ?? ""
    }

    // MARK: - Termination

    /// Asks the app to quit; falls back to SIGTERM for non-GUI processes.
    @discardableResult
    func quit(pid: Int32) -> Bool {
        if let app = NSRunningApplication(processIdentifier: pid) {
            return app.terminate()
        }
        return kill(pid, SIGTERM) == 0
    }

    @discardableResult
    func forceQuit(pid: Int32) -> Bool {
        if let app = NSRunningApplication(processIdentifier: pid), app.forceTerminate() {
            return true
        }
        return kill(pid, SIGKILL) == 0
    }
}
