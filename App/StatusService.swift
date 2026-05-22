import Foundation
import Combine
import os

@MainActor
final class StatusService: ObservableObject {
    static let shared = StatusService()

    @Published private(set) var listeners: Int? = nil
    @Published private(set) var stationName: String? = nil
    @Published private(set) var streamStart: Date? = nil
    @Published private(set) var lastUpdated: Date? = nil

    private var timer: Timer?
    private let foregroundInterval: TimeInterval = 10
    private let backgroundInterval: TimeInterval = 30
    private let session: URLSession = {
        let cfg = URLSessionConfiguration.ephemeral
        cfg.timeoutIntervalForRequest = 5
        return URLSession(configuration: cfg)
    }()
    private let logger = Logger(subsystem: "dev.devopsradio.menubar", category: "status")

    private init() {}

    func start(foreground: Bool = false) {
        timer?.invalidate()
        Task { await refresh() }
        let interval = foreground ? foregroundInterval : backgroundInterval
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            Task { @MainActor in await self?.refresh() }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    func refresh() async {
        do {
            let (data, _) = try await session.data(from: RadioEndpoints.statusJSON)
            let payload = try JSONDecoder().decode(IcecastStatus.self, from: data)
            if let s = payload.source {
                self.listeners = s.listeners
                self.stationName = s.serverName.isEmpty ? nil : s.serverName
                self.streamStart = s.streamStart
                self.lastUpdated = Date()
            }
        } catch {
            logger.debug("status refresh failed: \(error.localizedDescription, privacy: .public)")
        }
    }
}
