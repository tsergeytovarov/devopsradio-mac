import SwiftUI
import KeyboardShortcuts

struct HotkeysSettingsView: View {
    var body: some View {
        Form {
            KeyboardShortcuts.Recorder("Play / Stop:", name: .togglePlay)
            KeyboardShortcuts.Recorder("Toggle Keyboard ASMR:", name: .toggleKeyboardASMR)
            KeyboardShortcuts.Recorder("Toggle Cafe ASMR:", name: .toggleCafeASMR)
        }
        .padding(20)
        .frame(width: 420)
    }
}
