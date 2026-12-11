import SwiftUI

/// Feature entry point: wires the wardrobe's use cases from the container.
enum WardrobeFeature {
    static let descriptor = FeatureDescriptor(
        id: .wardrobe,
        title: "Wardrobe",
        symbol: "cabinet",
        selectedSymbol: "cabinet.fill",
        placement: .tab
    ) { container in
        AnyView(WardrobeScreen(
            viewModel: WardrobeViewModel(
                store: container.store,
                toggleFavorite: container.toggleItemFavorite,
                deleteItem: container.deleteItem,
                clearWardrobe: container.clearWardrobe,
                addItem: container.router.isAvailable(.addItem) ? { container.router.openAddItem() } : nil
            ),
            makeDetail: { id in
                ItemDetailViewModel(
                    itemID: id,
                    store: container.store,
                    toggleFavorite: container.toggleItemFavorite,
                    deleteItem: container.deleteItem
                )
            }
        ))
    }
}
