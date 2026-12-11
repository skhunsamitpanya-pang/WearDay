import Foundation

/// Curated garment palette. Each color knows its tone family, which the
/// stylist uses for simple color-harmony scoring.
nonisolated enum GarmentColor: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case white, cream, champagne, beige, nude, camel, brown
    case grey, black, navy, denim, lightBlue
    case sage, olive, mustard
    case rose, berry, burgundy, red, lavender
    case gold, silver

    enum Tone: Sendable { case neutral, warm, cool, earthy, metallic }

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .white: "White"
        case .cream: "Cream"
        case .champagne: "Champagne"
        case .beige: "Beige"
        case .nude: "Nude"
        case .camel: "Camel"
        case .brown: "Brown"
        case .grey: "Grey"
        case .black: "Black"
        case .navy: "Navy"
        case .denim: "Denim"
        case .lightBlue: "Light Blue"
        case .sage: "Sage"
        case .olive: "Olive"
        case .mustard: "Mustard"
        case .rose: "Rose"
        case .berry: "Berry"
        case .burgundy: "Burgundy"
        case .red: "Red"
        case .lavender: "Lavender"
        case .gold: "Gold"
        case .silver: "Silver"
        }
    }

    var hex: UInt32 {
        switch self {
        case .white: 0xF7F4EF
        case .cream: 0xEFE5D3
        case .champagne: 0xE6D3B3
        case .beige: 0xD6BE9C
        case .nude: 0xE0B9A2
        case .camel: 0xB8865B
        case .brown: 0x6E4B36
        case .grey: 0x9C9A9E
        case .black: 0x2D2A2E
        case .navy: 0x27344F
        case .denim: 0x5B7BA3
        case .lightBlue: 0xA9C5E0
        case .sage: 0xA5B79C
        case .olive: 0x6E7348
        case .mustard: 0xD2A33A
        case .rose: 0xE3A6B1
        case .berry: 0x9C3D5E
        case .burgundy: 0x6F2335
        case .red: 0xC03A3A
        case .lavender: 0xBDB1DB
        case .gold: 0xCDA65E
        case .silver: 0xC5CAD1
        }
    }

    var tone: Tone {
        switch self {
        case .white, .cream, .champagne, .beige, .grey, .black, .navy, .denim, .nude: .neutral
        case .camel, .brown, .olive, .mustard: .earthy
        case .rose, .berry, .burgundy, .red: .warm
        case .lightBlue, .sage, .lavender: .cool
        case .gold, .silver: .metallic
        }
    }

    /// Nearest palette color for an arbitrary RGB value (used by photo detection).
    static func nearest(red: Double, green: Double, blue: Double, among palette: [GarmentColor] = allCases) -> GarmentColor {
        palette.min { lhs, rhs in
            lhs.hex.distance(red: red, green: green, blue: blue) < rhs.hex.distance(red: red, green: green, blue: blue)
        } ?? .grey
    }
}

nonisolated extension UInt32 {
    var rgb: (r: Double, g: Double, b: Double) {
        (Double((self >> 16) & 0xFF) / 255, Double((self >> 8) & 0xFF) / 255, Double(self & 0xFF) / 255)
    }

    var luminance: Double { let c = rgb; return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b }

    func mixed(with other: UInt32, amount: Double) -> UInt32 {
        let a = rgb, b = other.rgb
        func ch(_ x: Double, _ y: Double) -> UInt32 { UInt32(((x + (y - x) * amount) * 255).rounded()) }
        return (ch(a.r, b.r) << 16) | (ch(a.g, b.g) << 8) | ch(a.b, b.b)
    }

    func distance(red: Double, green: Double, blue: Double) -> Double {
        let c = rgb
        // Weighted Euclidean distance, closer to perceived difference.
        return 2 * pow(c.r - red, 2) + 4 * pow(c.g - green, 2) + 3 * pow(c.b - blue, 2)
    }
}
