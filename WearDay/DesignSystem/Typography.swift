import SwiftUI
import CoreText

/// Typography: Cormorant Garamond (titles) and Karla (UI) when bundled in
/// Resources/Fonts, otherwise Apple's New York and SF Pro.
/// Sizes scale with Dynamic Type.
enum AppFont {
    static func serif(_ size: CGFloat, weight: Font.Weight = .bold, relativeTo style: Font.TextStyle = .title) -> Font {
        if let name = FontRegistrar.serifName(for: weight) {
            return .custom(name, size: size, relativeTo: style)
        }
        return .system(size: scaled(size, style), weight: weight, design: .serif)
    }

    static func sans(_ size: CGFloat, weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        if let name = FontRegistrar.sansName(for: weight) {
            return .custom(name, size: size, relativeTo: style)
        }
        return .system(size: scaled(size, style), weight: weight)
    }

    private static func scaled(_ size: CGFloat, _ style: Font.TextStyle) -> CGFloat {
        UIFontMetrics(forTextStyle: style.uiTextStyle).scaledValue(for: size)
    }
}

/// Registers any .ttf/.otf files bundled with the app at launch.
enum FontRegistrar {
    private(set) static var available: Set<String> = []

    static func registerBundledFonts() {
        let urls = (Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? [])
            + (Bundle.main.urls(forResourcesWithExtension: "otf", subdirectory: nil) ?? [])
        for url in urls {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
        let candidates = ["CormorantGaramond-Medium", "CormorantGaramond-SemiBold", "CormorantGaramond-Bold",
                          "Karla-Regular", "Karla-Medium", "Karla-SemiBold", "Karla-Bold"]
        available = Set(candidates.filter { UIFont(name: $0, size: 12) != nil })
    }

    static func serifName(for weight: Font.Weight) -> String? {
        let name = switch weight {
        case .medium, .regular, .light: "CormorantGaramond-Medium"
        case .semibold: "CormorantGaramond-SemiBold"
        default: "CormorantGaramond-Bold"
        }
        return available.contains(name) ? name : nil
    }

    static func sansName(for weight: Font.Weight) -> String? {
        let name = switch weight {
        case .medium: "Karla-Medium"
        case .semibold: "Karla-SemiBold"
        case .bold, .heavy, .black: "Karla-Bold"
        default: "Karla-Regular"
        }
        return available.contains(name) ? name : nil
    }
}

private extension Font.TextStyle {
    var uiTextStyle: UIFont.TextStyle {
        switch self {
        case .largeTitle: .largeTitle
        case .title: .title1
        case .title2: .title2
        case .title3: .title3
        case .headline: .headline
        case .subheadline: .subheadline
        case .callout: .callout
        case .footnote: .footnote
        case .caption: .caption1
        case .caption2: .caption2
        default: .body
        }
    }
}
