import Foundation

/// One position on the outfit board, holding exactly one item.
nonisolated struct OutfitSlot: Identifiable, Hashable, Codable, Sendable {
    var id: UUID
    var category: GarmentCategory
    var itemID: UUID

    init(id: UUID = UUID(), category: GarmentCategory, itemID: UUID) {
        self.id = id
        self.category = category
        self.itemID = itemID
    }
}

nonisolated struct Outfit: Identifiable, Hashable, Codable, Sendable {
    var id: UUID
    var name: String
    var occasion: Occasion
    var slots: [OutfitSlot]
    var createdAt: Date
    var isFavorite: Bool

    init(id: UUID = UUID(), name: String, occasion: Occasion, slots: [OutfitSlot], createdAt: Date = .now, isFavorite: Bool = false) {
        self.id = id
        self.name = name
        self.occasion = occasion
        self.slots = slots
        self.createdAt = createdAt
        self.isFavorite = isFavorite
    }

    var itemIDs: [UUID] { slots.map(\.itemID) }
}

/// An outfit assigned to a calendar day.
nonisolated struct PlannedOutfit: Identifiable, Hashable, Codable, Sendable {
    var id: UUID
    /// Start of the planned day.
    var day: Date
    var outfitID: UUID
    var isWorn: Bool

    init(id: UUID = UUID(), day: Date, outfitID: UUID, isWorn: Bool = false) {
        self.id = id
        self.day = day
        self.outfitID = outfitID
        self.isWorn = isWorn
    }
}

/// Everything the app persists, used for loading and demo-data resets.
nonisolated struct WardrobeSnapshot: Sendable {
    var items: [ClothingItem]
    var outfits: [Outfit]
    var plans: [PlannedOutfit]

    static let empty = WardrobeSnapshot(items: [], outfits: [], plans: [])
}
