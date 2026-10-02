import Foundation

// MARK: - DeletionRecord

struct DeletionRecord: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    let date: Date
    let path: String
    let displayName: String
    let source: String      // category id, "uninstaller", "maintenance"…
    let bytes: Int64
    let movedToTrash: Bool
    let succeeded: Bool

    var sizeFormatted: String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }
}

// MARK: - DeletionLogService

/// Append-only record of everything the app removed, stored as JSON in
/// `~/Library/Application Support/MacCleaner/deletion-log.json`.
///
/// Inspired by MacOptimizer's `DeletionLogService`: without it a cleaner is a
/// black box, and the user has no way to tell what disappeared and when.
final class DeletionLogService {

    static let shared = DeletionLogService()

    private let fm = FileManager.default
    private let queue = DispatchQueue(label: "com.maccleaner.deletionlog")
    private let maxRecords = 5_000

    private init() {}

    var logURL: URL {
        let base = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fm.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support")
        return base
            .appendingPathComponent("MacCleaner", isDirectory: true)
            .appendingPathComponent("deletion-log.json")
    }

    // MARK: Write

    func append(_ records: [DeletionRecord]) {
        guard !records.isEmpty,
              UserDefaults.standard.bool(forKey: AppSettings.Key.logDeletions) else { return }

        queue.sync {
            var all = readUnsafe()
            all.append(contentsOf: records)
            if all.count > maxRecords {
                all.removeFirst(all.count - maxRecords)
            }
            writeUnsafe(all)
        }
    }

    func append(_ record: DeletionRecord) { append([record]) }

    // MARK: Read

    func recent(limit: Int = 500) -> [DeletionRecord] {
        queue.sync { Array(readUnsafe().suffix(limit).reversed()) }
    }

    func totalBytesFreed() -> Int64 {
        queue.sync { readUnsafe().filter(\.succeeded).reduce(0) { $0 + $1.bytes } }
    }

    func clear() {
        queue.sync {
            try? fm.removeItem(at: logURL)
        }
    }

    // MARK: Private (always called on `queue`)

    private func readUnsafe() -> [DeletionRecord] {
        guard let data = try? Data(contentsOf: logURL) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode([DeletionRecord].self, from: data)) ?? []
    }

    private func writeUnsafe(_ records: [DeletionRecord]) {
        let dir = logURL.deletingLastPathComponent()
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted]
        guard let data = try? encoder.encode(records) else { return }
        try? data.write(to: logURL, options: .atomic)
    }
}
