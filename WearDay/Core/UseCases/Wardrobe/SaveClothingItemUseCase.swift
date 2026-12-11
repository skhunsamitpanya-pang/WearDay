import Foundation

/// Adds or updates a wardrobe item, optionally with a new photo.
struct SaveClothingItemUseCase {
    let store: WardrobeStore
    let photos: any PhotoStoring

    func callAsFunction(_ item: ClothingItem, photo: Data? = nil) {
        var item = item
        if let photo {
            photos.save(photo, for: item.id)
            item.hasPhoto = true
        }
        store.save(item)
    }
}
