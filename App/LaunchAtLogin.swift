import Foundation
import ServiceManagement
import AppKit
import os

@MainActor
final class LaunchAtLogin: ObservableObject {
    static let shared = LaunchAtLogin()

    @Published private(set) var isEnabled: Bool = false
    @Published private(set) var lastError: String? = nil

    private let logger = Logger(subsystem: "dev.devopsradio.menubar", category: "launchAtLogin")
    private var activationObserver: NSObjectProtocol?

    private init() {
        refresh()
        observeWorkspaceActivation()
    }

    deinit {
        if let activationObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(activationObserver)
        }
    }

    /// Re-read the current SMAppService status. Called on init, after every register/unregister,
    /// and on workspace activation (in case the user toggled it in System Settings).
    func refresh() {
        let status = SMAppService.mainApp.status
        isEnabled = (status == .enabled)
        logger.debug("status=\(String(describing: status), privacy: .public)")
    }

    func setEnabled(_ value: Bool) {
        do {
            if value {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            lastError = nil
        } catch {
            lastError = error.localizedDescription
            logger.error("setEnabled(\(value)) failed: \(error.localizedDescription, privacy: .public)")
        }
        refresh()
    }

    private func observeWorkspaceActivation() {
        let nc = NSWorkspace.shared.notificationCenter
        activationObserver = nc.addObserver(forName: NSWorkspace.didActivateApplicationNotification,
                                            object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
    }
}
