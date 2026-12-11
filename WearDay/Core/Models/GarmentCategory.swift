import Foundation

/// The outfit slot a garment fills ("Kategorie"). One outfit holds at most one
/// item per category, except jewelry and accessories which may repeat.
nonisolated enum GarmentCategory: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case top
    case bottom
    case dress
    case outerwear
    case legwear
    case shoes
    case bag
    case jewelry
    case accessory

    var id: String { rawValue }

    /// Singular, used as slot title ("Oberteil").
    var slotName: String {
        switch self {
        case .top: "Oberteil"
        case .bottom: "Unterteil"
        case .dress: "Kleid"
        case .outerwear: "Jacke"
        case .legwear: "Strümpfe"
        case .shoes: "Schuhe"
        case .bag: "Tasche"
        case .jewelry: "Schmuck"
        case .accessory: "Accessoire"
        }
    }

    /// Plural, used for wardrobe filters ("Oberteile").
    var pluralName: String {
        switch self {
        case .top: "Oberteile"
        case .bottom: "Hosen & Röcke"
        case .dress: "Kleider"
        case .outerwear: "Jacken"
        case .legwear: "Strümpfe"
        case .shoes: "Schuhe"
        case .bag: "Taschen"
        case .jewelry: "Schmuck"
        case .accessory: "Accessoires"
        }
    }

    var symbol: String {
        switch self {
        case .top: "tshirt"
        case .bottom: "rectangle.split.2x1"
        case .dress: "figure.stand.dress"
        case .outerwear: "jacket"
        case .legwear: "line.3.horizontal"
        case .shoes: "shoe"
        case .bag: "handbag"
        case .jewelry: "sparkle"
        case .accessory: "sunglasses"
        }
    }

    /// Large, full-width slots on the outfit board.
    var isPrimary: Bool {
        switch self {
        case .top, .bottom, .dress, .outerwear, .shoes: true
        default: false
        }
    }

    /// Whether an outfit may contain several slots of this category.
    var allowsMultipleSlots: Bool { self == .jewelry || self == .accessory }

    /// Visual order on the board, head to toe.
    var sortOrder: Int {
        switch self {
        case .outerwear: 0
        case .top: 1
        case .dress: 2
        case .bottom: 3
        case .legwear: 4
        case .shoes: 5
        case .bag: 6
        case .jewelry: 7
        case .accessory: 8
        }
    }

    var kinds: [GarmentKind] { GarmentKind.allCases.filter { $0.defaultCategory == self } }
}
