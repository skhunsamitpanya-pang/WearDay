import Foundation

/// "Pick from wardrobe": swaps exactly one slot for a chosen wardrobe item.
struct SelectOutfitItemUseCase {
    func callAsFunction(_ item: ClothingItem, forSlot slotID: UUID, in slots: [OutfitSlot]) -> [OutfitSlot] {
        guard let index = slots.firstIndex(where: { $0.id == slotID }) else { return slots }
        return OutfitRules.selectOutfitItem(slots, slotIndex: index, newItem: item)
    }
}
