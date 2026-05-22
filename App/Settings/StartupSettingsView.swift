import SwiftUI

struct StartupSettingsView: View {
    @EnvironmentObject var launchAtLogin: LaunchAtLogin

    var body: some View {
        Form {
            Toggle("Launch at login", isOn: Binding(
                get: { launchAtLogin.isEnabled },
                set: { launchAtLogin.setEnabled($0) }
            ))

            if let err = launchAtLogin.lastError {
                Text("Failed: \(err)")
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.top, 4)
                Text("Open System Settings → General → Login Items to manage this manually.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("DevOpsRadio will start automatically when you log in to your Mac.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
        }
        .padding(20)
        .frame(width: 420)
    }
}
