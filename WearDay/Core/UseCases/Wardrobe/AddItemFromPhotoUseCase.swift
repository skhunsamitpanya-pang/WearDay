import Foundation

/// Recognizes a photo and saves it straight to the wardrobe (bulk import).
struct AddItemFromPhotoUseCase {
    let detectGarment: DetectGarmentUseCase
    let saveItem: SaveClothingItemUseCase

    @discardableResult
    func callAsFunction(imageData: Data) async -> ClothingItem? {
        guard let recognition = await detectGarment(imageData: imageData) else { return nil }
        return saveItem(ClothingItem(recognition: recognition), photo: recognition.photoData)
    }
}
