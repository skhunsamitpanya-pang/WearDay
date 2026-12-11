import Foundation

/// Saves (or updates) an outfit and optionally plans it for a day.
struct SaveOutfitUseCase {
    let store: WardrobeStore
    let planOutfit: PlanOutfitUseCase

    @discardableResult
    func callAsFunction(_ outfit: Outfit, planOn day: Date? = nil) -> Outfit {
        store.save(outfit)
        if let day { planOutfit(outfit.id, on: day) }
        return outfit
    }
}
