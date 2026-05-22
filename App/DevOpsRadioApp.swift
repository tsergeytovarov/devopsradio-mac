import SwiftUI
import os

@main
struct DevOpsRadioApp: App {
    @StateObject private var engine = RadioEngine.shared
    @StateObject private var status = StatusService.shared
    @StateObject private var schedule = ScheduleController.shared
    @StateObject private var launchAtLogin = LaunchAtLogin.shared

    private static let logger = Logger(subsystem: "dev.devopsradio.menubar", category: "url")

    init() {
        NowPlayingController.shared.attach(to: RadioEngine.shared)
        ShortcutsController.shared.attach(to: RadioEngine.shared)
        ScheduleController.shared.attach(to: RadioEngine.shared)
        StatusService.shared.start(foreground: false)
        LaunchAtLogin.shared.refresh()
    }

    var body: some Scene {
        MenuBarExtra {
            ControlsView()
                .environmentObject(engine)
                .environmentObject(status)
                .frame(width: 320)
                .onOpenURL(perform: Self.handleURL)
        } label: {
            Image(systemName: engine.isPlaying ? "radio.fill" : "radio")
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsScene()
                .environmentObject(engine)
                .environmentObject(schedule)
                .environmentObject(launchAtLogin)
                .onOpenURL(perform: Self.handleURL)
        }
    }

    /// Dispatches `devopsradio://play` and `devopsradio://stop` to the engine.
    /// Attached to both scenes because SwiftUI's URL routing varies by macOS version
    /// for menu-bar / Settings windows; the handler is idempotent.
    @MainActor
    private static func handleURL(_ url: URL) {
        logger.info("onOpenURL: \(url.absoluteString, privacy: .public)")
        guard url.scheme == "devopsradio" else { return }
        switch url.host {
        case "play":
            RadioEngine.shared.play()
        case "stop":
            RadioEngine.shared.stop()
        default:
            logger.debug("unknown URL host: \(url.host ?? "nil", privacy: .public)")
        }
    }
}
