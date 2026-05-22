import SwiftUI

@main
struct DevOpsRadioApp: App {
    @StateObject private var engine = RadioEngine.shared
    @StateObject private var status = StatusService.shared

    init() {
        NowPlayingController.shared.attach(to: RadioEngine.shared)
        ShortcutsController.shared.attach(to: RadioEngine.shared)
        StatusService.shared.start(foreground: false)
    }

    var body: some Scene {
        MenuBarExtra {
            ControlsView()
                .environmentObject(engine)
                .environmentObject(status)
                .frame(width: 320)
        } label: {
            Image(systemName: engine.isPlaying ? "radio.fill" : "radio")
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsScene()
                .environmentObject(engine)
        }
    }
}
