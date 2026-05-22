import SwiftUI

@main
struct DevOpsRadioApp: App {
    @StateObject private var engine = RadioEngine.shared
    @StateObject private var status = StatusService.shared

    init() {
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
    }
}
