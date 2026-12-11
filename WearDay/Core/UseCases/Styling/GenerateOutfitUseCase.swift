import Foundation

/// Lets the stylist compose a full outfit from the wardrobe.
struct GenerateOutfitUseCase {
    let store: WardrobeStore
    let stylist: any StylistEngine

    func callAsFunction(context: StylingContext) async -> OutfitSuggestion {
        await stylist.generateOutfit(context: context, wardrobe: store.items)
    }
}
