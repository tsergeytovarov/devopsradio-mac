import Foundation
import AppKit
import Combine
import os

@MainActor
final class ScheduleController: ObservableObject {
    static let shared = ScheduleController()

    @Published var schedule: Schedule = .default {
        didSet {
            persist()
            reschedule()
        }
    }
    @Published private(set) var nextEvent: Schedule.Event? = nil

    private weak var engine: RadioEngine?
    private var timer: Timer?
    private var sleepObservers: [NSObjectProtocol] = []
    private let logger = Logger(subsystem: "dev.devopsradio.menubar", category: "schedule")
    private let key = "schedule"

    private init() {
        restore()
    }

    func attach(to engine: RadioEngine) {
        self.engine = engine
        observeSleepWake()
        reschedule()
        applyCurrentWindow()
    }

    deinit {
        for obs in sleepObservers {
            NSWorkspace.shared.notificationCenter.removeObserver(obs)
        }
    }

    // MARK: - Sleep/wake
    private func observeSleepWake() {
        let nc = NSWorkspace.shared.notificationCenter
        let wake = nc.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in
                self?.reschedule()
                self?.applyCurrentWindow()
            }
        }
        sleepObservers.append(wake)
    }

    // MARK: - Persistence
    private func restore() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let s = try? JSONDecoder().decode(Schedule.self, from: data) else { return }
        self.schedule = s
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(schedule) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    // MARK: - Scheduling
    private func reschedule() {
        timer?.invalidate()
        timer = nil
        guard schedule.enabled else { nextEvent = nil; return }
        guard let evt = schedule.nextEvent(after: Date()) else { nextEvent = nil; return }
        nextEvent = evt
        let interval = max(evt.date.timeIntervalSinceNow, 1)
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            Task { @MainActor in self?.fire(evt) }
        }
        logger.info("Next event: \(String(describing: evt.kind), privacy: .public) at \(evt.date, privacy: .public)")
    }

    private func fire(_ evt: Schedule.Event) {
        switch evt.kind {
        case .start: engine?.play()
        case .stop:  engine?.stop()
        }
        reschedule()
    }

    /// If we boot up inside the scheduled window, make sure the player is playing.
    private func applyCurrentWindow() {
        guard schedule.enabled, let engine else { return }
        if schedule.isInsideWindow(at: Date()) && !engine.isPlaying {
            engine.play()
        }
    }
}
