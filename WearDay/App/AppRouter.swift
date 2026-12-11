import Foundation
import Observation

/// Cross-feature navigation. Features never import each other; they ask
/// the router, and the router only offers what is registered.
@Observable
final class AppRouter {
    /// A request for the stylist, sent from other features.
    enum StylistRequest: Equatable {
        case editOutfit(UUID)
        case styleDay(Date)
    }

    var selectedTab: FeatureID = FeatureRegistry.initialTab
    var isPrimaryActionPresented = false
    /// Set by other features, consumed by the stylist.
    var stylistRequest: StylistRequest?

    let availableFeatures: Set<FeatureID>

    init(features: [FeatureID]) {
        availableFeatures = Set(features)
    }

    func isAvailable(_ feature: FeatureID) -> Bool { availableFeatures.contains(feature) }

    func openStylist(_ request: StylistRequest) {
        guard isAvailable(.stylist) else { return }
        stylistRequest = request
        selectedTab = .stylist
    }

    /// Opens the "+" sheet to add an item, if that feature is registered.
    func openAddItem() {
        guard isAvailable(.addItem) else { return }
        isPrimaryActionPresented = true
    }

    func open(_ feature: FeatureID) {
        guard isAvailable(feature) else { return }
        selectedTab = feature
    }
}
