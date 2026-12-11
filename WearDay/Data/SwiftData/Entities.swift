import Foundation
import SwiftData

// SwiftData entities. They store raw values only and map to/from the plain
// domain structs, so nothing outside `Data/` depends on SwiftData.

@Model
final class ClothingItemEntity {
    @Attribute(.unique) var id: UUID
    var name: String
    var categoryRaw: String
    var kindRaw: String
    var colorRaw: String
    var seasonsRaw: [String]
    var occasionsRaw: [String]
    var isFavorite: Bool
    var wearCount: Int
    var lastWornAt: Date?
    var createdAt: Date
    var hasPhoto: Bool

    init(_ item: ClothingItem) {
        id = item.id
        name = item.name
        categoryRaw = item.category.rawValue
        kindRaw = item.kind.rawValue
        colorRaw = item.color.rawValue
        seasonsRaw = item.seasons.map(\.rawValue)
        occasionsRaw = item.occasions.map(\.rawValue)
        isFavorite = item.isFavorite
        wearCount = item.wearCount
        lastWornAt = item.lastWornAt
        createdAt = item.createdAt
        hasPhoto = item.hasPhoto
    }

    func update(from item: ClothingItem) {
        name = item.name
        categoryRaw = item.category.rawValue
        kindRaw = item.kind.rawValue
        colorRaw = item.color.rawValue
        seasonsRaw = item.seasons.map(\.rawValue)
        occasionsRaw = item.occasions.map(\.rawValue)
        isFavorite = item.isFavorite
        wearCount = item.wearCount
        lastWornAt = item.lastWornAt
        hasPhoto = item.hasPhoto
    }

    var domain: ClothingItem? {
        guard let category = GarmentCategory(rawValue: categoryRaw),
              let color = GarmentColor(rawValue: colorRaw) else { return nil }
        return ClothingItem(
            id: id,
            name: name,
            category: category,
            kind: GarmentKind(rawValue: kindRaw) ?? .other,
            color: color,
            seasons: Set(seasonsRaw.compactMap(Season.init(rawValue:))),
            occasions: Set(occasionsRaw.compactMap(Occasion.init(rawValue:))),
            isFavorite: isFavorite,
            wearCount: wearCount,
            lastWornAt: lastWornAt,
            createdAt: createdAt,
            hasPhoto: hasPhoto
        )
    }
}

@Model
final class OutfitEntity {
    @Attribute(.unique) var id: UUID
    var name: String
    var occasionRaw: String
    var slotsData: Data
    var createdAt: Date
    var isFavorite: Bool

    init(_ outfit: Outfit) {
        id = outfit.id
        name = outfit.name
        occasionRaw = outfit.occasion.rawValue
        slotsData = (try? JSONEncoder().encode(outfit.slots)) ?? Data()
        createdAt = outfit.createdAt
        isFavorite = outfit.isFavorite
    }

    func update(from outfit: Outfit) {
        name = outfit.name
        occasionRaw = outfit.occasion.rawValue
        slotsData = (try? JSONEncoder().encode(outfit.slots)) ?? Data()
        isFavorite = outfit.isFavorite
    }

    var domain: Outfit {
        Outfit(
            id: id,
            name: name,
            occasion: Occasion(rawValue: occasionRaw) ?? .casual,
            slots: (try? JSONDecoder().decode([OutfitSlot].self, from: slotsData)) ?? [],
            createdAt: createdAt,
            isFavorite: isFavorite
        )
    }
}

@Model
final class PlannedOutfitEntity {
    @Attribute(.unique) var id: UUID
    var day: Date
    var outfitID: UUID
    var isWorn: Bool

    init(_ plan: PlannedOutfit) {
        id = plan.id
        day = plan.day
        outfitID = plan.outfitID
        isWorn = plan.isWorn
    }

    func update(from plan: PlannedOutfit) {
        day = plan.day
        outfitID = plan.outfitID
        isWorn = plan.isWorn
    }

    var domain: PlannedOutfit { PlannedOutfit(id: id, day: day, outfitID: outfitID, isWorn: isWorn) }
}
