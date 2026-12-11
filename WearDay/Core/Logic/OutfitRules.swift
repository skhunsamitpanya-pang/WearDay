import Foundation

nonisolated enum StepDirection: Hashable, Sendable {
    case previous, next
}

/// The four core outfit rules, as pure functions (ported from the web app).
///
/// 1. Swiping ‹ / › only ever shows the exact same kind (`garmentGroup`).
/// 2. Items already used in another slot are skipped (`nextSameKindItem`).
/// 3. "Pick from wardrobe" swaps exactly one slot (`selectOutfitItem`).
/// 4. The slot header shows kind and counter, e.g. "PANTS · 2/2".
nonisolated enum OutfitRules {
    private static let subtypeGroup: [GarmentKind: GarmentGroup] = [
        .tshirt: .tshirt,
        .sweater: .sweater,
        .shirt: .shirt,
        .blouse: .shirt,
        .top: .top,
        .jeans: .pants,
        .trousers: .pants,
        .skirt: .skirt,
        .shorts: .shorts,
        .dress: .dress,
        .jacket: .jacket,
        .blazer: .jacket,
        .coat: .coat,
        .tights: .tights,
        .sneakers: .sneakers,
        .boots: .boots,
        .heels: .heels,
        .flats: .flats,
        .sandals: .sandals,
        .bag: .bag,
        .necklace: .necklace,
        .earrings: .earrings,
        .bracelet: .bracelet,
        .ring: .ring,
        .watch: .watch,
        .belt: .belt,
        .scarf: .scarf,
        .hat: .hat,
        .sunglasses: .sunglasses,
        .hairAccessory: .hair,
    ]

    /// Kind detection: subtype first, then name hints, then the category.
    static func garmentGroup(category: GarmentCategory, kind: GarmentKind?, name: String) -> GarmentGroup {
        if let kind, let group = subtypeGroup[kind] { return group }
        let name = name.lowercased()
        if ["tights", "legging", "stocking", "sock"].contains(where: name.contains) { return .tights }
        if ["hair", "scrunchie", "clip", "headband"].contains(where: name.contains) { return .hair }
        return .category(category)
    }

    /// Replaces the item of one slot and leaves every other slot untouched.
    /// Returns the slots unchanged if the category does not match or the
    /// item is already worn in another slot.
    static func selectOutfitItem(_ slots: [OutfitSlot], slotIndex: Int, newItem: ClothingItem) -> [OutfitSlot] {
        guard slots.indices.contains(slotIndex), slots[slotIndex].category == newItem.category else { return slots }
        let isDuplicate = slots.indices.contains { $0 != slotIndex && slots[$0].itemID == newItem.id }
        guard !isDuplicate else { return slots }
        var result = slots
        result[slotIndex].itemID = newItem.id
        return result
    }

    /// Next item of the same kind in the given direction, wrapping around and
    /// skipping items that are already worn in other slots.
    static func nextSameKindItem(
        rowItems: [ClothingItem],
        currentID: UUID,
        direction: StepDirection,
        outfitItemIDs: Set<UUID>
    ) -> UUID {
        let total = rowItems.count
        guard total > 0 else { return currentID }
        let currentIndex = rowItems.firstIndex { $0.id == currentID } ?? 0
        let step = direction == .previous ? -1 : 1
        for k in 1...total {
            let index = ((currentIndex + step * k) % total + total) % total
            let candidate = rowItems[index]
            if candidate.id == currentID || !outfitItemIDs.contains(candidate.id) {
                return candidate.id
            }
        }
        return currentID
    }

    /// All wardrobe items an item can be swiped through: same category and kind.
    static func rowItems(for item: ClothingItem, in wardrobe: [ClothingItem]) -> [ClothingItem] {
        let group = item.group
        return wardrobe
            .filter { $0.category == item.category && $0.group == group }
            .sorted { ($0.createdAt, $0.id.uuidString) < ($1.createdAt, $1.id.uuidString) }
    }

    /// Slot header text, e.g. "PANTS · 2/2".
    static func slotHeader(for item: ClothingItem, in wardrobe: [ClothingItem]) -> String {
        let row = rowItems(for: item, in: wardrobe)
        let position = (row.firstIndex { $0.id == item.id } ?? 0) + 1
        return "\(item.group.displayName.uppercased()) · \(position)/\(max(row.count, 1))"
    }
}
