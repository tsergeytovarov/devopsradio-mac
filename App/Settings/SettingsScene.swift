import SwiftUI

struct SettingsScene: View {
    var body: some View {
        TabView {
            HotkeysSettingsView()
                .tabItem { Label("Hotkeys", systemImage: "keyboard") }
            Text("Schedule (coming next phase)")
                .padding(40)
                .tabItem { Label("Schedule", systemImage: "calendar") }
        }
        .frame(width: 480, height: 280)
    }
}
