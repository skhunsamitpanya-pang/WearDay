import SwiftUI

/// Identifies a feature in the app shell.
enum FeatureID: String, Hashable, CaseIterable {
    case wardrobe, outfits, addItem, stylist, calendar
}

/// Everything the shell needs to show a feature. Each feature folder in
/// `Features/` exposes exactly one of these (see `*Feature.swift`).
struct FeatureDescriptor: Identifiable {
    enum Placement {
        /// A tab in the floating tab bar.
        case tab
        /// The raised center button; the view is shown as a sheet.
        case primaryAction
    }

    let id: FeatureID
    let title: String
    let symbol: String
    var selectedSymbol: String?
    let placement: Placement
    let makeView: (AppContainer) -> AnyView
}

/// The list of features in the app, in tab-bar order.
///
/// To remove a feature: delete its line here and its folder in `Features/`.
/// Other features only reach it through `AppRouter`, which hides links to
/// features that are not registered.
enum FeatureRegistry {
    static let all: [FeatureDescriptor] = [
        WardrobeFeature.descriptor,
        OutfitsFeature.descriptor,
        AddItemFeature.descriptor,
        StylistFeature.descriptor,
        CalendarFeature.descriptor,
    ]

    /// The tab selected at launch: the stylist if present.
    static var initialTab: FeatureID {
        all.first { $0.id == .stylist }?.id ?? all.first { $0.placement == .tab }?.id ?? .wardrobe
    }
}
