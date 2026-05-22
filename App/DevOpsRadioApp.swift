import SwiftUI

@main
struct DevOpsRadioApp: App {
    @StateObject private var engine = RadioEngine.shared

    var body: some Scene {
        MenuBarExtra {
            ControlsView()
                .environmentObject(engine)
                .frame(width: 320)
        } label: {
            Image(systemName: engine.isPlaying ? "radio.fill" : "radio")
        }
        .menuBarExtraStyle(.window)
    }
}
