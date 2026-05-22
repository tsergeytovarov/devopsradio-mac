import SwiftUI
import KeyboardShortcuts

struct HotkeysSettingsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Global hotkeys")
            VStack(alignment: .leading, spacing: 12) {
                KeyboardShortcuts.Recorder("Play / Stop:", name: .togglePlay)
                KeyboardShortcuts.Recorder("Toggle Keyboard ASMR:", name: .toggleKeyboardASMR)
                KeyboardShortcuts.Recorder("Toggle Cafe ASMR:", name: .toggleCafeASMR)
            }
            Spacer()
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.voidBlack)
        .foregroundStyle(Color.white)
        .font(BrutalFont.body)
    }

    private func sectionHeader(_ text: LocalizedStringKey) -> some View {
        HStack(spacing: 0) {
            Text("> ").foregroundStyle(Color.brutalGreen)
            Text(text).foregroundStyle(Color.brutalMuted)
        }
        .font(BrutalFont.label)
    }
}
