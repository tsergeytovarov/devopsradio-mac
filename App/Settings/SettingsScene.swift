import SwiftUI

struct SettingsScene: View {
    var body: some View {
        TabView {
            HotkeysSettingsView()
                .tabItem { Label("Hotkeys", systemImage: "keyboard") }
            ScheduleSettingsView()
                .tabItem { Label("Schedule", systemImage: "calendar") }
            StartupSettingsView()
                .tabItem { Label("Startup", systemImage: "power") }
            AboutSettingsView()
                .tabItem { Label("About", systemImage: "info.circle") }
        }
        .frame(width: 520, height: 380)
        .background(Color.voidBlack)
        .font(BrutalFont.body)
    }
}
