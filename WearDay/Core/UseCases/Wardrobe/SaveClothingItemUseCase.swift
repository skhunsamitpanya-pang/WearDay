import Foundation

/// Adds or updates a wardrobe item, optionally with a new photo.
struct SaveClothingItemUseCase {
    let store: WardrobeStore
    let photos: any PhotoStoring

    /// Returns the item as stored.
    @discardableResult
    func callAsFunction(_ item: ClothingItem, photo: Data? = nil) -> ClothingItem {
        var item = item
        if let photo {
            photos.save(photo, for: item.id)
            item.hasPhoto = true
        }
        store.save(item)
        return item
    }
}
