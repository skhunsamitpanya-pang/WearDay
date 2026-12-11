import Foundation

/// A single piece in the wardrobe.
nonisolated struct ClothingItem: Identifiable, Hashable, Codable, Sendable {
    var id: UUID
    var name: String
    var category: GarmentCategory
    var kind: GarmentKind
    var color: GarmentColor
    var seasons: Set<Season>
    var occasions: Set<Occasion>
    var isFavorite: Bool
    var wearCount: Int
    var lastWornAt: Date?
    var createdAt: Date
    /// The photo itself lives in `PhotoStoring`, keyed by `id`.
    var hasPhoto: Bool

    init(
        id: UUID = UUID(),
        name: String,
        category: GarmentCategory? = nil,
        kind: GarmentKind,
        color: GarmentColor,
        seasons: Set<Season> = Set(Season.allCases),
        occasions: Set<Occasion> = [.casual],
        isFavorite: Bool = false,
        wearCount: Int = 0,
        lastWornAt: Date? = nil,
        createdAt: Date = .now,
        hasPhoto: Bool = false
    ) {
        self.id = id
        self.name = name
        self.category = category ?? kind.defaultCategory
        self.kind = kind
        self.color = color
        self.seasons = seasons
        self.occasions = occasions
        self.isFavorite = isFavorite
        self.wearCount = wearCount
        self.lastWornAt = lastWornAt
        self.createdAt = createdAt
        self.hasPhoto = hasPhoto
    }

    /// The swipe group ("Type") this item belongs to.
    var group: GarmentGroup { OutfitRules.garmentGroup(category: category, kind: kind, name: name) }
}
