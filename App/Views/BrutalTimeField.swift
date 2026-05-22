import SwiftUI

/// Brutalist-styled time field: mono digits + tiny up/down chevrons.
/// Two-cell layout: HH : MM.
struct BrutalTimeField: View {
    @Binding var hour: Int
    @Binding var minute: Int

    var body: some View {
        HStack(spacing: 4) {
            digitField(value: $hour, range: 0...23)
            Text(":")
                .font(BrutalFont.body)
                .foregroundStyle(Color.brutalMuted)
            digitField(value: $minute, range: 0...59)
        }
    }

    private func digitField(value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        HStack(spacing: 6) {
            Text(String(format: "%02d", value.wrappedValue))
                .font(BrutalFont.body)
                .foregroundStyle(Color.brutalGreen)
                .frame(minWidth: 22, alignment: .trailing)
                .monospacedDigit()
            VStack(spacing: 1) {
                stepperButton(symbol: "▴") {
                    value.wrappedValue = value.wrappedValue >= range.upperBound ? range.lowerBound : value.wrappedValue + 1
                }
                stepperButton(symbol: "▾") {
                    value.wrappedValue = value.wrappedValue <= range.lowerBound ? range.upperBound : value.wrappedValue - 1
                }
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(Color.elevateBlack)
        .brutalBorder()
        .accessibilityElement(children: .ignore)
        .accessibilityValue("\(value.wrappedValue)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment:
                value.wrappedValue = value.wrappedValue >= range.upperBound ? range.lowerBound : value.wrappedValue + 1
            case .decrement:
                value.wrappedValue = value.wrappedValue <= range.lowerBound ? range.upperBound : value.wrappedValue - 1
            @unknown default: break
            }
        }
    }

    private func stepperButton(symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(symbol)
                .font(.system(size: 8, design: .monospaced))
                .foregroundStyle(Color.brutalMuted)
                .frame(width: 12, height: 9)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var h = 9
        @State private var m = 30
        var body: some View {
            BrutalTimeField(hour: $h, minute: $m)
                .padding()
                .background(Color.voidBlack)
        }
    }
    return PreviewWrapper()
}
