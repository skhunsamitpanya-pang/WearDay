import SwiftUI

/// Feature entry point: the raised "+" button in the tab bar.
enum AddItemFeature {
    static let descriptor = FeatureDescriptor(
        id: .addItem,
        title: "Add item",
        symbol: "plus",
        placement: .primaryAction
    ) { container in
        AnyView(AddItemScreen(viewModel: AddItemViewModel(
            saveItem: container.saveItem,
            detectGarment: container.detectGarment,
            addItemFromPhoto: container.addItemFromPhoto
        )))
    }
}
