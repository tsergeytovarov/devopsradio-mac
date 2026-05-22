import AppKit
import SwiftUI
import os

@main
struct DevOpsRadioApp: App {
    @StateObject private var engine = RadioEngine.shared
    @StateObject private var status = StatusService.shared
    @StateObject private var schedule = ScheduleController.shared
    @StateObject private var launchAtLogin = LaunchAtLogin.shared

    private static let logger = Logger(subsystem: "dev.devopsradio.menubar", category: "url")
    private let urlEventHandler = URLEventHandler()

    init() {
        NowPlayingController.shared.attach(to: RadioEngine.shared)
        ShortcutsController.shared.attach(to: RadioEngine.shared)
        ScheduleController.shared.attach(to: RadioEngine.shared)
        StatusService.shared.start(foreground: false)
        LaunchAtLogin.shared.refresh()

        // SwiftUI's `onOpenURL` doesn't fire reliably for `LSUIElement` apps with
        // no visible window. Hook the AppleEvent directly so URLs work even when
        // the menu-bar popover is closed.
        NSAppleEventManager.shared().setEventHandler(
            urlEventHandler,
            andSelector: #selector(URLEventHandler.handleAppleEvent(_:withReplyEvent:)),
            forEventClass: AEEventClass(kInternetEventClass),
            andEventID: AEEventID(kAEGetURL)
        )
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
    /// Called from the AppleEvent handler (primary path) and from `onOpenURL`
    /// on both scenes (belt-and-suspenders); the handler is idempotent.
    @MainActor
    fileprivate static func handleURL(_ url: URL) {
        logger.info("onOpenURL: \(url.absoluteString, privacy: .public)")
        guard url.scheme == "devopsradio" else { return }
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

private final class URLEventHandler: NSObject {
    private static let logger = Logger(subsystem: "dev.devopsradio.menubar", category: "url")

    @objc func handleAppleEvent(_ event: NSAppleEventDescriptor, withReplyEvent: NSAppleEventDescriptor) {
        guard
            let urlString = event.paramDescriptor(forKeyword: AEKeyword(keyDirectObject))?.stringValue,
            let url = URL(string: urlString)
        else {
            Self.logger.error("AppleEvent GetURL: missing or unparseable URL")
            return
        }
        Task { @MainActor in
            DevOpsRadioApp.handleURL(url)
        }
    }
}
