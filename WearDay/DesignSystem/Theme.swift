import SwiftUI

/// WearDay design tokens: soft rosé and deep berry (light) with a matching
/// dark palette.
enum Theme {
    static let background = Color(light: 0xFBF4F3, dark: 0x1A1316)
    static let backgroundTop = Color(light: 0xF8EBEB, dark: 0x251A1E)
    static let backgroundBottom = Color(light: 0xFAF5F4, dark: 0x151012)
    static let foreground = Color(light: 0x4A333B, dark: 0xF4E7EA)
    static let card = Color(light: 0xFCF9F8, dark: 0x271D21)
    static let primary = Color(light: 0xC36777, dark: 0xDD8E9C)
    static let primaryDeep = Color(light: 0xB85868, dark: 0xE89AA8)
    static let secondary = Color(light: 0xF2E4E6, dark: 0x3A2A30)
    static let muted = Color(light: 0x826E75, dark: 0xB59FA7)
    static let border = Color(light: 0xE9DCDD, dark: 0x3C2D33)
    static let gold = Color(light: 0xB88E52, dark: 0xD8B37A)

    static let roseGradient = LinearGradient(
        colors: [Color(hex: 0xCF7182), Color(hex: 0xB85868)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    /// The 160° soft page gradient.
    static let softGradient = LinearGradient(
        colors: [backgroundTop, backgroundBottom],
        startPoint: UnitPoint(x: 0.33, y: 0), endPoint: UnitPoint(x: 0.67, y: 1)
    )
    /// Subtle backdrop behind garment artwork.
    static let artworkBackdrop = RadialGradient(
        colors: [Color(light: 0xFFFFFF, dark: 0x30242A), Color(light: 0xF6ECEC, dark: 0x241A1E)],
        center: .center, startRadius: 4, endRadius: 220
    )

    static let shadow = Color(hex: 0xB85868, opacity: 0.22)
    static let cardRadius: CGFloat = 24
}

nonisolated extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        let c = hex.rgb
        self.init(.sRGB, red: c.r, green: c.g, blue: c.b, opacity: opacity)
    }

    /// A color that adapts to light and dark mode.
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

nonisolated extension UIColor {
    convenience init(hex: UInt32) {
        let c = hex.rgb
        self.init(red: c.r, green: c.g, blue: c.b, alpha: 1)
    }
}

// MARK: - Modifiers

extension View {
    /// Card surface: warm white, hairline border, soft rosé shadow.
    func cardStyle(radius: CGFloat = Theme.cardRadius, shadow: Bool = true) -> some View {
        background(Theme.card, in: .rect(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius).strokeBorder(Theme.border, lineWidth: 1))
            .shadow(color: shadow ? Theme.shadow : .clear, radius: 14, y: 9)
    }

    func screenBackground() -> some View {
        background(Theme.softGradient.ignoresSafeArea())
    }
}
