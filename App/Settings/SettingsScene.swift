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
        }
        .frame(width: 520, height: 360)
        .background(Color.voidBlack)
        .font(BrutalFont.body)
    }
}
