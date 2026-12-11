import Foundation
import Observation
import OSLog

/// Observable, in-memory source of truth for the UI, written through to a
/// `WardrobeRepository`. Views and view models *read* from the store;
/// all *changes* go through use cases (see `Core/UseCases`).
@Observable
final class WardrobeStore {
    private(set) var items: [ClothingItem] = [] {
        didSet { itemsByID = Dictionary(items.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a }) }
    }
    private(set) var outfits: [Outfit] = []
    private(set) var plans: [PlannedOutfit] = []
    private(set) var itemsByID: [UUID: ClothingItem] = [:]

    @ObservationIgnored private let repository: any WardrobeRepository
    @ObservationIgnored private let logger = Logger(subsystem: "WearDay", category: "WardrobeStore")
    @ObservationIgnored private let calendar = Calendar.wearDay

    init(repository: any WardrobeRepository) {
        self.repository = repository
        reload()
    }

    // MARK: Queries

    func item(id: UUID) -> ClothingItem? { itemsByID[id] }
    func outfit(id: UUID) -> Outfit? { outfits.first { $0.id == id } }
    func items(of outfit: Outfit) -> [ClothingItem] { outfit.slots.compactMap { itemsByID[$0.itemID] } }
    func outfits(containing itemID: UUID) -> [Outfit] { outfits.filter { $0.itemIDs.contains(itemID) } }
    func plan(on day: Date) -> PlannedOutfit? { plans.first { calendar.isDate($0.day, inSameDayAs: day) } }
    func plans(for outfitID: UUID) -> [PlannedOutfit] { plans.filter { $0.outfitID == outfitID }.sorted { $0.day < $1.day } }

    // MARK: Writes (called by use cases)

    func reload() {
        do {
            let snapshot = try repository.loadSnapshot()
            items = snapshot.items
            outfits = snapshot.outfits
            plans = snapshot.plans
        } catch {
            logger.error("Loading failed: \(error.localizedDescription)")
        }
    }

    func save(_ item: ClothingItem) {
        items.upsert(item)
        persist { try $0.upsert(item) }
    }

    func removeItem(id: UUID) {
        items.removeAll { $0.id == id }
        persist { try $0.deleteItem(id: id) }
    }

    func save(_ outfit: Outfit) {
        outfits.upsert(outfit)
        persist { try $0.upsert(outfit) }
    }

    func removeOutfit(id: UUID) {
        outfits.removeAll { $0.id == id }
        persist { try $0.deleteOutfit(id: id) }
    }

    func save(_ plan: PlannedOutfit) {
        plans.upsert(plan)
        persist { try $0.upsert(plan) }
    }

    func removePlan(id: UUID) {
        plans.removeAll { $0.id == id }
        persist { try $0.deletePlan(id: id) }
    }

    func replaceAll(with snapshot: WardrobeSnapshot) {
        persist { try $0.replaceAll(with: snapshot) }
        items = snapshot.items
        outfits = snapshot.outfits
        plans = snapshot.plans
    }

    private func persist(_ operation: (any WardrobeRepository) throws -> Void) {
        do {
            try operation(repository)
        } catch {
            logger.error("Saving failed: \(error.localizedDescription)")
        }
    }
}
