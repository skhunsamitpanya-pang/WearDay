import SwiftUI

/// Feature entry point: wires the wardrobe's use cases from the container.
enum WardrobeFeature {
    static let descriptor = FeatureDescriptor(
        id: .wardrobe,
        title: "Schrank",
        symbol: "cabinet",
        selectedSymbol: "cabinet.fill",
        placement: .tab
    ) { container in
        AnyView(WardrobeScreen(
            viewModel: WardrobeViewModel(
                store: container.store,
                toggleFavorite: container.toggleItemFavorite,
                deleteItem: container.deleteItem,
                resetDemoData: container.resetDemoData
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
