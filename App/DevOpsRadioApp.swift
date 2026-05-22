import SwiftUI

@main
struct DevOpsRadioApp: App {
    var body: some Scene {
        MenuBarExtra("DevOpsRadio", systemImage: "radio") {
            Text("DevOpsRadio")
                .padding()
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
        .menuBarExtraStyle(.window)
    }
}
