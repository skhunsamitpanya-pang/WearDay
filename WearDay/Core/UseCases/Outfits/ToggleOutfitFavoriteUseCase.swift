import Foundation

struct ToggleOutfitFavoriteUseCase {
    let store: WardrobeStore

    func callAsFunction(_ outfitID: UUID) {
        guard var outfit = store.outfit(id: outfitID) else { return }
        outfit.isFavorite.toggle()
        store.save(outfit)
    }
}
