import Foundation

/// Persistence boundary. The app only talks to this protocol; SwiftData is
/// one implementation (`SwiftDataWardrobeRepository`), memory is another.
protocol WardrobeRepository: AnyObject {
    func loadSnapshot() throws -> WardrobeSnapshot
    func upsert(_ item: ClothingItem) throws
    func deleteItem(id: UUID) throws
    func upsert(_ outfit: Outfit) throws
    func deleteOutfit(id: UUID) throws
    func upsert(_ plan: PlannedOutfit) throws
    func deletePlan(id: UUID) throws
    func replaceAll(with snapshot: WardrobeSnapshot) throws
}

/// Non-persistent repository for previews and tests.
final class InMemoryWardrobeRepository: WardrobeRepository {
    private var snapshot: WardrobeSnapshot

    init(snapshot: WardrobeSnapshot = .empty) { self.snapshot = snapshot }

    func loadSnapshot() throws -> WardrobeSnapshot { snapshot }
    func upsert(_ item: ClothingItem) throws { snapshot.items.upsert(item) }
    func deleteItem(id: UUID) throws { snapshot.items.removeAll { $0.id == id } }
    func upsert(_ outfit: Outfit) throws { snapshot.outfits.upsert(outfit) }
    func deleteOutfit(id: UUID) throws { snapshot.outfits.removeAll { $0.id == id } }
    func upsert(_ plan: PlannedOutfit) throws { snapshot.plans.upsert(plan) }
    func deletePlan(id: UUID) throws { snapshot.plans.removeAll { $0.id == id } }
    func replaceAll(with snapshot: WardrobeSnapshot) throws { self.snapshot = snapshot }
}

nonisolated extension Array where Element: Identifiable {
    /// Replaces the element with the same id, or appends it.
    mutating func upsert(_ element: Element) {
        if let index = firstIndex(where: { $0.id == element.id }) {
            self[index] = element
        } else {
            append(element)
        }
    }
}
