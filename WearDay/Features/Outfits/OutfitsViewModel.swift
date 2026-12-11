import Foundation
import Observation

@Observable
final class OutfitsViewModel {
    var selectedOccasion: Occasion?
    var showFavoritesOnly = false

    @ObservationIgnored private let store: WardrobeStore
    @ObservationIgnored private let toggleFavoriteUseCase: ToggleOutfitFavoriteUseCase
    @ObservationIgnored private let deleteOutfitUseCase: DeleteOutfitUseCase
    @ObservationIgnored private let planOutfitUseCase: PlanOutfitUseCase
    @ObservationIgnored private let markWornUseCase: MarkOutfitWornUseCase
    @ObservationIgnored let router: AppRouter

    init(
        store: WardrobeStore,
        toggleFavorite: ToggleOutfitFavoriteUseCase,
        deleteOutfit: DeleteOutfitUseCase,
        planOutfit: PlanOutfitUseCase,
        markWorn: MarkOutfitWornUseCase,
        router: AppRouter
    ) {
        self.store = store
        toggleFavoriteUseCase = toggleFavorite
        deleteOutfitUseCase = deleteOutfit
        planOutfitUseCase = planOutfit
        markWornUseCase = markWorn
        self.router = router
    }

    var totalCount: Int { store.outfits.count }

    var filteredOutfits: [Outfit] {
        store.outfits
            .filter { (selectedOccasion == nil || $0.occasion == selectedOccasion) && (!showFavoritesOnly || $0.isFavorite) }
            .sorted { $0.createdAt > $1.createdAt }
    }

    var canEditInStylist: Bool { router.isAvailable(.stylist) }
    var canPlan: Bool { router.isAvailable(.calendar) }

    func outfit(id: UUID) -> Outfit? { store.outfit(id: id) }
    func items(of outfit: Outfit) -> [ClothingItem] { store.items(of: outfit) }

    func nextPlanLabel(for outfit: Outfit) -> String? {
        let today = Calendar.wearDay.startOfDay(for: .now)
        guard let next = store.plans(for: outfit.id).first(where: { $0.day >= today }) else { return nil }
        return Calendar.wearDay.isDateInToday(next.day)
            ? "Heute geplant"
            : "Geplant · \(next.day.formatted(.dateTime.day().month(.abbreviated).locale(.wearDay)))"
    }

    func plannedDays(for outfit: Outfit) -> [PlannedOutfit] { store.plans(for: outfit.id) }

    func toggleFavorite(_ outfit: Outfit) { toggleFavoriteUseCase(outfit.id) }
    func delete(_ outfit: Outfit) { deleteOutfitUseCase(outfit.id) }
    func plan(_ outfit: Outfit, on day: Date) { planOutfitUseCase(outfit.id, on: day) }
    func markWornToday(_ outfit: Outfit) { markWornUseCase(outfit.id, on: .now) }
    func editInStylist(_ outfit: Outfit) { router.openStylist(.editOutfit(outfit.id)) }
}
