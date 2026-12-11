import Foundation

/// Records that an outfit was worn on a day: bumps every item's wear count
/// and marks the calendar entry as worn.
struct MarkOutfitWornUseCase {
    let store: WardrobeStore
    let planOutfit: PlanOutfitUseCase

    func callAsFunction(_ outfitID: UUID, on day: Date) {
        guard let outfit = store.outfit(id: outfitID) else { return }
        for var item in store.items(of: outfit) {
            item.wearCount += 1
            item.lastWornAt = day
            store.save(item)
        }
        planOutfit(outfitID, on: day)
        if var plan = store.plan(on: day) {
            plan.isWorn = true
            store.save(plan)
        }
    }
}
