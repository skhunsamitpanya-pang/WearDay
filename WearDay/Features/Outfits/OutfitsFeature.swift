import SwiftUI

/// Feature entry point: wires the outfit list's use cases from the container.
enum OutfitsFeature {
    static let descriptor = FeatureDescriptor(
        id: .outfits,
        title: "Outfits",
        symbol: "rectangle.stack",
        selectedSymbol: "rectangle.stack.fill",
        placement: .tab
    ) { container in
        AnyView(OutfitsScreen(viewModel: OutfitsViewModel(
            store: container.store,
            toggleFavorite: container.toggleOutfitFavorite,
            deleteOutfit: container.deleteOutfit,
            planOutfit: container.planOutfit,
            markWorn: container.markOutfitWorn,
            router: container.router
        )))
    }
}
