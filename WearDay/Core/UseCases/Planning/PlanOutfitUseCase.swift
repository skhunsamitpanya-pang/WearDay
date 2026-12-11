import Foundation

/// Assigns an outfit to a calendar day (one outfit per day) or clears it.
struct PlanOutfitUseCase {
    let store: WardrobeStore
    var calendar = Calendar.wearDay

    func callAsFunction(_ outfitID: UUID, on day: Date) {
        let start = calendar.startOfDay(for: day)
        var plan = store.plan(on: start) ?? PlannedOutfit(day: start, outfitID: outfitID)
        plan.outfitID = outfitID
        plan.isWorn = false
        store.save(plan)
    }

    func clear(on day: Date) {
        guard let plan = store.plan(on: day) else { return }
        store.removePlan(id: plan.id)
    }
}
