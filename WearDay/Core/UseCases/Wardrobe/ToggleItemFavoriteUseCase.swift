import Foundation

struct ToggleItemFavoriteUseCase {
    let store: WardrobeStore

    func callAsFunction(_ itemID: UUID) {
        guard var item = store.item(id: itemID) else { return }
        item.isFavorite.toggle()
        store.save(item)
    }
}
