import SwiftUI

/// ASCII volume bar that adapts its cell count to the available width.
/// `▓` for filled cells, `░` for empty. Tap or drag anywhere to set value.
struct ASCIIVolumeBar: View {
    @Binding var value: Float          // 0.0 ... 1.0

    /// Approx render width of the block glyphs `▓░` for SF Mono at 12pt.
    private let glyphWidth: CGFloat = 7.5
    private let horizontalPadding: CGFloat = 10

    var body: some View {
        GeometryReader { geo in
            let usableWidth = max(geo.size.width - horizontalPadding * 2, 1)
            let cellCount = max(10, Int(floor(usableWidth / glyphWidth)))
            ZStack(alignment: .leading) {
                Color.elevateBlack
                Text(barString(cellCount: cellCount))
                    .font(BrutalFont.body)
                    .foregroundStyle(Color.brutalGreen)
                    .padding(.horizontal, horizontalPadding)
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

    private func barString(cellCount: Int) -> String {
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
