import Foundation

/// ‹ / ›: moves one slot to the next item of exactly the same kind,
/// skipping items that are already worn in other slots.
struct CycleOutfitItemUseCase {
    let store: WardrobeStore

    func callAsFunction(slotID: UUID, in slots: [OutfitSlot], direction: StepDirection) -> [OutfitSlot] {
        guard let index = slots.firstIndex(where: { $0.id == slotID }),
              let current = store.item(id: slots[index].itemID) else { return slots }
        let nextID = OutfitRules.nextSameKindItem(
            rowItems: OutfitRules.rowItems(for: current, in: store.items),
            currentID: current.id,
            direction: direction,
            outfitItemIDs: Set(slots.map(\.itemID))
        )
        guard nextID != current.id, let next = store.item(id: nextID) else { return slots }
        return OutfitRules.selectOutfitItem(slots, slotIndex: index, newItem: next)
    }

    func canCycle(slotID: UUID, in slots: [OutfitSlot]) -> Bool {
        callAsFunction(slotID: slotID, in: slots, direction: .next) != slots
    }
}
