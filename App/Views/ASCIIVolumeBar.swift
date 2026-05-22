import SwiftUI

/// 14-cell ASCII volume bar. `▓` for filled cells, `░` for empty.
/// Tap or drag anywhere along the bar to set the value.
struct ASCIIVolumeBar: View {
    @Binding var value: Float          // 0.0 ... 1.0
    private let cellCount = 14

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Color.elevateBlack
                Text(barString)
                    .font(BrutalFont.body)
                    .foregroundStyle(Color.brutalGreen)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
            }
            .brutalBorder()
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        let fraction = max(0, min(1, drag.location.x / max(geo.size.width, 1)))
                        value = Float(fraction)
                    }
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Volume")
            .accessibilityValue("\(Int(value * 100)) percent")
            .accessibilityAdjustableAction { direction in
                let delta: Float = 0.05
                switch direction {
                case .increment: value = min(1, value + delta)
                case .decrement: value = max(0, value - delta)
                @unknown default: break
                }
            }
        }
        .frame(height: 28)
    }

    private var barString: String {
        let clamped = max(0, min(1, value))
        let filled = Int((Float(cellCount) * clamped).rounded())
        return String(repeating: "▓", count: filled) + String(repeating: "░", count: cellCount - filled)
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var v: Float = 0.6
        var body: some View {
            ASCIIVolumeBar(value: $v)
                .padding()
                .background(Color.voidBlack)
        }
    }
    return PreviewWrapper()
}
