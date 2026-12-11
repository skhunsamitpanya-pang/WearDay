import Foundation

/// Deletes an item, its photo, and removes it from every saved outfit.
struct DeleteClothingItemUseCase {
    let store: WardrobeStore
    let photos: any PhotoStoring

    func callAsFunction(_ itemID: UUID) {
        for var outfit in store.outfits(containing: itemID) {
            outfit.slots.removeAll { $0.itemID == itemID }
            store.save(outfit)
        }
        photos.delete(for: itemID)
        store.removeItem(id: itemID)
    }
}
