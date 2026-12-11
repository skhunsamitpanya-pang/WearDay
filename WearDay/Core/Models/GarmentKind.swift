import Foundation

/// The concrete kind of a garment ("Art" / subtype), e.g. jeans or blouse.
nonisolated enum GarmentKind: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case tshirt, sweater, shirt, blouse, top
    case jeans, trousers, skirt, shorts
    case dress
    case jacket, blazer, coat
    case tights
    case sneakers, boots, heels, flats, sandals
    case bag
    case necklace, earrings, bracelet, ring, watch
    case belt, scarf, hat, sunglasses, hairAccessory
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .tshirt: "T-Shirt"
        case .sweater: "Pullover"
        case .shirt: "Hemd"
        case .blouse: "Bluse"
        case .top: "Top"
        case .jeans: "Jeans"
        case .trousers: "Hose"
        case .skirt: "Rock"
        case .shorts: "Shorts"
        case .dress: "Kleid"
        case .jacket: "Jacke"
        case .blazer: "Blazer"
        case .coat: "Mantel"
        case .tights: "Strumpfhose"
        case .sneakers: "Sneaker"
        case .boots: "Stiefel"
        case .heels: "High Heels"
        case .flats: "Ballerinas & Loafer"
        case .sandals: "Sandalen"
        case .bag: "Tasche"
        case .necklace: "Kette"
        case .earrings: "Ohrringe"
        case .bracelet: "Armband"
        case .ring: "Ring"
        case .watch: "Uhr"
        case .belt: "Gürtel"
        case .scarf: "Schal"
        case .hat: "Hut"
        case .sunglasses: "Sonnenbrille"
        case .hairAccessory: "Haarschmuck"
        case .other: "Sonstiges"
        }
    }

    /// Category suggested when adding an item of this kind.
    var defaultCategory: GarmentCategory {
        switch self {
        case .tshirt, .sweater, .shirt, .blouse, .top: .top
        case .jeans, .trousers, .skirt, .shorts: .bottom
        case .dress: .dress
        case .jacket, .blazer, .coat: .outerwear
        case .tights: .legwear
        case .sneakers, .boots, .heels, .flats, .sandals: .shoes
        case .bag: .bag
        case .necklace, .earrings, .bracelet, .ring, .watch: .jewelry
        case .belt, .scarf, .hat, .sunglasses, .hairAccessory, .other: .accessory
        }
    }
}

/// The "swipe group" of a garment: ‹ / › only ever cycles within one group.
/// Jeans and trousers share `.pants`, blouses and shirts share `.shirt`.
nonisolated enum GarmentGroup: Hashable, Sendable {
    case tshirt, sweater, shirt, top
    case pants, skirt, shorts
    case dress
    case jacket, coat
    case tights
    case sneakers, boots, heels, flats, sandals
    case bag
    case necklace, earrings, bracelet, ring, watch
    case belt, scarf, hat, sunglasses, hair
    /// Fallback when neither subtype nor name identify the kind.
    case category(GarmentCategory)

    /// Label shown on the slot header, e.g. "HOSE · 2/2".
    var displayName: String {
        switch self {
        case .tshirt: "T-Shirt"
        case .sweater: "Pullover"
        case .shirt: "Bluse & Hemd"
        case .top: "Top"
        case .pants: "Hose"
        case .skirt: "Rock"
        case .shorts: "Shorts"
        case .dress: "Kleid"
        case .jacket: "Jacke"
        case .coat: "Mantel"
        case .tights: "Strumpfhose"
        case .sneakers: "Sneaker"
        case .boots: "Stiefel"
        case .heels: "High Heels"
        case .flats: "Flache Schuhe"
        case .sandals: "Sandalen"
        case .bag: "Tasche"
        case .necklace: "Kette"
        case .earrings: "Ohrringe"
        case .bracelet: "Armband"
        case .ring: "Ring"
        case .watch: "Uhr"
        case .belt: "Gürtel"
        case .scarf: "Schal"
        case .hat: "Hut"
        case .sunglasses: "Sonnenbrille"
        case .hair: "Haarschmuck"
        case .category(let category): category.slotName
        }
    }
}
