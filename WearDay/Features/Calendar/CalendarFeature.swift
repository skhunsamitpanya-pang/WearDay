import SwiftUI

/// Feature entry point: wires the calendar's use cases from the container.
enum CalendarFeature {
    static let descriptor = FeatureDescriptor(
        id: .calendar,
        title: "Kalender",
        symbol: "calendar",
        placement: .tab
    ) { container in
        AnyView(CalendarScreen(viewModel: CalendarViewModel(
            store: container.store,
            planOutfit: container.planOutfit,
            markWorn: container.markOutfitWorn,
            getForecast: container.getForecast,
            router: container.router
        )))
    }
}
