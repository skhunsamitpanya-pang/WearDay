import SwiftUI

/// Feature entry point: wires the stylist's use cases from the container.
enum StylistFeature {
    static let descriptor = FeatureDescriptor(
        id: .stylist,
        title: "Stylistin",
        symbol: "sparkle",
        placement: .tab
    ) { container in
        AnyView(StylistScreen(
            viewModel: StylistViewModel(
                store: container.store,
                generateOutfit: container.generateOutfit,
                suggestReplacement: container.suggestReplacement,
                cycleOutfitItem: container.cycleOutfitItem,
                selectOutfitItem: container.selectOutfitItem,
                addOutfitSlot: container.addOutfitSlot,
                saveOutfit: container.saveOutfit,
                getForecast: container.getForecast
            ),
            router: container.router
        ))
    }
}
