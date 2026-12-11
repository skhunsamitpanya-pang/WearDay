import Foundation

/// Deletes every item, photo, outfit and calendar entry.
struct ClearWardrobeUseCase {
    let store: WardrobeStore
    let photos: any PhotoStoring

    func callAsFunction() {
        photos.deleteAll()
        store.replaceAll(with: .empty)
    }
}
