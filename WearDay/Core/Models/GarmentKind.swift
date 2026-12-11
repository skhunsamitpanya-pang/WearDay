import Foundation

/// The concrete kind of a garment (subtype), e.g. jeans or blouse.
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
        case .sweater: "Sweater"
        case .shirt: "Shirt"
        case .blouse: "Blouse"
        case .top: "Top"
        case .jeans: "Jeans"
        case .trousers: "Trousers"
        case .skirt: "Skirt"
        case .shorts: "Shorts"
        case .dress: "Dress"
        case .jacket: "Jacket"
        case .blazer: "Blazer"
        case .coat: "Coat"
        case .tights: "Tights"
        case .sneakers: "Sneakers"
        case .boots: "Boots"
        case .heels: "Heels"
        case .flats: "Flats & Loafers"
        case .sandals: "Sandals"
        case .bag: "Bag"
        case .necklace: "Necklace"
        case .earrings: "Earrings"
        case .bracelet: "Bracelet"
        case .ring: "Ring"
        case .watch: "Watch"
        case .belt: "Belt"
        case .scarf: "Scarf"
        case .hat: "Hat"
        case .sunglasses: "Sunglasses"
        case .hairAccessory: "Hair Accessory"
        case .other: "Other"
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

    /// Label shown on the slot header, e.g. "PANTS · 2/2".
    var displayName: String {
        switch self {
        case .tshirt: "T-Shirt"
        case .sweater: "Sweater"
        case .shirt: "Blouse & Shirt"
        case .top: "Top"
        case .pants: "Pants"
        case .skirt: "Skirt"
        case .shorts: "Shorts"
        case .dress: "Dress"
        case .jacket: "Jacket"
        case .coat: "Coat"
        case .tights: "Tights"
        case .sneakers: "Sneakers"
        case .boots: "Boots"
        case .heels: "Heels"
        case .flats: "Flats"
        case .sandals: "Sandals"
        case .bag: "Bag"
        case .necklace: "Necklace"
        case .earrings: "Earrings"
        case .bracelet: "Bracelet"
        case .ring: "Ring"
        case .watch: "Watch"
        case .belt: "Belt"
        case .scarf: "Scarf"
        case .hat: "Hat"
        case .sunglasses: "Sunglasses"
        case .hair: "Hair Accessory"
        case .category(let category): category.slotName
        }
    }
}
