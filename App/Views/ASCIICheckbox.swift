import SwiftUI

/// `[x] label` / `[ ] label` toggle styled with the brutal palette.
struct ASCIICheckbox: View {
    @Binding var isOn: Bool
    let label: LocalizedStringKey
    var enabled: Bool = true

    var body: some View {
        Button {
            guard enabled else { return }
            isOn.toggle()
        } label: {
            HStack(spacing: 8) {
                Text(isOn ? "[x]" : "[ ]")
                    .font(BrutalFont.body)
                    .foregroundStyle(isOn ? Color.brutalGreen : Color.brutalMuted)
                Text(label)
                    .font(BrutalFont.body)
                    .foregroundStyle(enabled ? Color.white : Color.brutalMuted)
                Spacer()
            }
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .accessibilityAddTraits(.isToggle)
        .accessibilityValue(isOn ? "On" : "Off")
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var on = true
        @State private var off = false
        var body: some View {
            VStack(alignment: .leading) {
                ASCIICheckbox(isOn: $on, label: "Keyboard ASMR")
                ASCIICheckbox(isOn: $off, label: "Cafe Ambience")
                ASCIICheckbox(isOn: $off, label: "Disabled", enabled: false)
            }
            .padding()
            .background(Color.voidBlack)
        }
    }
    return PreviewWrapper()
}
