import SwiftUI

struct StartupSettingsView: View {
    @EnvironmentObject var launchAtLogin: LaunchAtLogin

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Startup")

            ASCIICheckbox(
                isOn: Binding(
                    get: { launchAtLogin.isEnabled },
                    set: { launchAtLogin.setEnabled($0) }
                ),
                label: "Launch at login"
            )

            if let err = launchAtLogin.lastError {
                Text(String(format: NSLocalizedString("Failed: %@", comment: ""), err))
                    .font(BrutalFont.label)
                    .foregroundStyle(Color.brutalRed)
                Text("Open System Settings → General → Login Items to manage this manually.")
                    .font(BrutalFont.label)
                    .foregroundStyle(Color.brutalMuted)
            } else {
                Text("DevOpsRadio will start automatically when you log in to your Mac.")
                    .font(BrutalFont.label)
                    .foregroundStyle(Color.brutalMuted)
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
