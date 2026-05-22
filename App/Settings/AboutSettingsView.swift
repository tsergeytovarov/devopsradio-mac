import SwiftUI

struct AboutSettingsView: View {
    private var version: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
        return "\(v) (\(b))"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader("About")

            VStack(alignment: .leading, spacing: 4) {
                Text("DevOpsRadio Mac")
                    .font(BrutalFont.title)
                    .foregroundStyle(Color.brutalGreen)
                Text(String(format: NSLocalizedString("Version %@", comment: ""), version))
                    .font(BrutalFont.label)
                    .foregroundStyle(Color.brutalMuted)
            }

            divider

            VStack(alignment: .leading, spacing: 6) {
                Text("Original project")
                    .font(BrutalFont.label)
                    .foregroundStyle(Color.brutalMuted)
                linkRow(label: "devopsradio.ru", url: "https://devopsradio.ru")
                Text("by @boombick (Andrey Sinitsyn)")
                    .font(BrutalFont.label)
                    .foregroundStyle(Color.brutalMuted)
                linkRow(label: "andrey.sinits.in", url: "https://andrey.sinits.in")
            }

            divider

            VStack(alignment: .leading, spacing: 6) {
                Text("This client")
                    .font(BrutalFont.label)
                    .foregroundStyle(Color.brutalMuted)
                Text("Unofficial native macOS client. MIT licensed.")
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

    private func linkRow(label: String, url: String) -> some View {
        HStack(spacing: 0) {
            Text("> ").foregroundStyle(Color.brutalGreen)
            Link(label, destination: URL(string: url)!)
                .foregroundStyle(Color.brutalGreen)
                .underline()
        }
        .font(BrutalFont.body)
    }

    private func sectionHeader(_ text: LocalizedStringKey) -> some View {
        HStack(spacing: 0) {
            Text("> ").foregroundStyle(Color.brutalGreen)
            Text(text).foregroundStyle(Color.brutalMuted)
        }
        .font(BrutalFont.label)
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.brutalBorder)
            .frame(height: 1)
    }
}
