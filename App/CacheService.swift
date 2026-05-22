import Foundation
import os

actor CacheService {
    static let shared = CacheService()

    private let session: URLSession = {
        let cfg = URLSessionConfiguration.ephemeral
        cfg.timeoutIntervalForRequest = 60
        return URLSession(configuration: cfg)
    }()
    private let logger = Logger(subsystem: "dev.devopsradio.menubar", category: "cache")

    /// Downloads `url` to the app's Caches dir (if not already present) and returns the local file URL.
    /// Naming: lastPathComponent. Re-downloads if the file is missing.
    func fetch(_ url: URL) async throws -> URL {
        let fm = FileManager.default
        let dir = try fm.url(for: .cachesDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            .appendingPathComponent("DevOpsRadio", isDirectory: true)
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)

        let dest = dir.appendingPathComponent(url.lastPathComponent)
        if fm.fileExists(atPath: dest.path) {
            return dest
        }

        logger.info("Downloading ASMR file: \(url.lastPathComponent, privacy: .public)")
        let (tmp, _) = try await session.download(from: url)
        // download(from:) returns a tmp URL that gets deleted when this scope ends — move immediately.
        try? fm.removeItem(at: dest)
        try fm.moveItem(at: tmp, to: dest)
        return dest
    }
}
