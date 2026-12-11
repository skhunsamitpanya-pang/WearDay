import Foundation

/// Deletes an outfit and every calendar entry that uses it.
struct DeleteOutfitUseCase {
    let store: WardrobeStore

    func callAsFunction(_ outfitID: UUID) {
        for plan in store.plans(for: outfitID) { store.removePlan(id: plan.id) }
        store.removeOutfit(id: outfitID)
    }
}
