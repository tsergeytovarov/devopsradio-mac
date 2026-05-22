import SwiftUI
import os

@main
struct DevOpsRadioApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var engine = RadioEngine.shared
    @StateObject private var status = StatusService.shared
    @StateObject private var schedule = ScheduleController.shared
    @StateObject private var launchAtLogin = LaunchAtLogin.shared

    static let logger = Logger(subsystem: "dev.devopsradio.menubar", category: "url")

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

    /// Dispatches `devopsradiomac://play`, `devopsradiomac://stop`, `devopsradiomac://toggle`
    /// to the engine. Called from the AppDelegate's `application(_:open:)` (primary path)
    /// and from `onOpenURL` on both scenes (belt-and-suspenders); the handler is idempotent.
    @MainActor
    static func handleURL(_ url: URL) {
        logger.info("handleURL: \(url.absoluteString, privacy: .public)")
        guard url.scheme == "devopsradiomac" else { return }
        switch url.host {
        case "play":
            RadioEngine.shared.play()
        case "stop":
            RadioEngine.shared.stop()
        case "toggle":
            RadioEngine.shared.toggle()
        default:
            logger.debug("unknown URL host: \(url.host ?? "nil", privacy: .public)")
        }
    }
}
