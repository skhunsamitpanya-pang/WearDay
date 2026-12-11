import Foundation

/// "✨ KI ersetzen": the stylist suggests an alternative for exactly one
/// slot while every other slot stays fixed.
struct SuggestReplacementUseCase {
    let store: WardrobeStore
    let stylist: any StylistEngine

    /// Returns the updated slots and the stylist's reasoning, or nil.
    func callAsFunction(slotID: UUID, in slots: [OutfitSlot], context: StylingContext) async -> (slots: [OutfitSlot], reason: String)? {
        guard let slot = slots.first(where: { $0.id == slotID }),
              let suggestion = await stylist.suggestReplacement(for: slot, in: slots, context: context, wardrobe: store.items),
              let index = slots.firstIndex(where: { $0.id == slotID }) else { return nil }
        let updated = OutfitRules.selectOutfitItem(slots, slotIndex: index, newItem: suggestion.item)
        return updated == slots ? nil : (updated, suggestion.reason)
    }
}
