import SwiftUI

extension Color {
    static let voidBlack    = Color(red: 0.047, green: 0.047, blue: 0.047) // #0c0c0c
    static let elevateBlack = Color(red: 0.102, green: 0.102, blue: 0.102) // #1a1a1a
    static let brutalGreen  = Color(red: 0,     green: 1,     blue: 0)     // #00ff00
    static let brutalYellow = Color(red: 1,     green: 1,     blue: 0)     // #ffff00
    static let brutalRed    = Color(red: 1,     green: 0.267, blue: 0.267) // #ff4444
    static let brutalMuted  = Color(red: 0.4,   green: 0.4,   blue: 0.4)   // #666666
    static let brutalBorder = Color(red: 0.2,   green: 0.2,   blue: 0.2)   // #333333
}

enum BrutalFont {
    /// 12pt monospaced — popup body text, control labels.
    static let body = Font.system(size: 12, design: .monospaced)
    /// 10pt monospaced — section headers, captions, footer.
    static let label = Font.system(size: 10, design: .monospaced)
    /// 13pt monospaced bold — status text, play button.
    static let title = Font.system(size: 13, weight: .bold, design: .monospaced)
}

/// Common visual primitives reused across views.
extension View {
    /// 1px brutal border outline using the `brutalBorder` color.
    func brutalBorder(color: Color = .brutalBorder, width: CGFloat = 1) -> some View {
        self.overlay(Rectangle().stroke(color, lineWidth: width))
    }
}
