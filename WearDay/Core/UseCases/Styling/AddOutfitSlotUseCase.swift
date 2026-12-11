import Foundation

/// Adds a new slot (e.g. a bag) filled with the stylist's best match.
struct AddOutfitSlotUseCase {
    let store: WardrobeStore
    let stylist: any StylistEngine

    /// Categories that can still be added to the given outfit.
    func addableCategories(for slots: [OutfitSlot]) -> [GarmentCategory] {
        let used = Set(slots.map(\.category))
        let worn = Set(slots.map(\.itemID))
        return GarmentCategory.allCases.filter { category in
            guard category.allowsMultipleSlots || !used.contains(category) else { return false }
            return store.items.contains { $0.category == category && !worn.contains($0.id) }
        }
    }

    func callAsFunction(_ category: GarmentCategory, to slots: [OutfitSlot], context: StylingContext) -> [OutfitSlot] {
        let worn = Set(slots.map(\.itemID))
        let alongside = slots.compactMap { store.item(id: $0.itemID) }
        guard let item = stylist.bestItem(in: category, excluding: worn, alongside: alongside, context: context, wardrobe: store.items) else { return slots }
        return (slots + [OutfitSlot(category: category, itemID: item.id)]).sorted { $0.category.sortOrder < $1.category.sortOrder }
    }
}
