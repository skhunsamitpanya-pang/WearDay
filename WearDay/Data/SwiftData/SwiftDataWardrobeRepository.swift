import Foundation
import SwiftData

/// On-device persistence with SwiftData. Purely local, no sync.
final class SwiftDataWardrobeRepository: WardrobeRepository {
    private let container: ModelContainer
    private var context: ModelContext { container.mainContext }

    init(inMemory: Bool = false) throws {
        let configuration = ModelConfiguration("WearDay", isStoredInMemoryOnly: inMemory)
        container = try ModelContainer(
            for: ClothingItemEntity.self, OutfitEntity.self, PlannedOutfitEntity.self,
            configurations: configuration
        )
    }

    func loadSnapshot() throws -> WardrobeSnapshot {
        let items = try context.fetch(FetchDescriptor<ClothingItemEntity>(sortBy: [SortDescriptor(\.createdAt)]))
        let outfits = try context.fetch(FetchDescriptor<OutfitEntity>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)]))
        let plans = try context.fetch(FetchDescriptor<PlannedOutfitEntity>(sortBy: [SortDescriptor(\.day)]))
        return WardrobeSnapshot(items: items.compactMap(\.domain), outfits: outfits.map(\.domain), plans: plans.map(\.domain))
    }

    func upsert(_ item: ClothingItem) throws {
        let id = item.id
        if let entity = try fetchOne(FetchDescriptor<ClothingItemEntity>(predicate: #Predicate { $0.id == id })) {
            entity.update(from: item)
        } else {
            context.insert(ClothingItemEntity(item))
        }
        try context.save()
    }

    func deleteItem(id: UUID) throws {
        try context.delete(model: ClothingItemEntity.self, where: #Predicate { $0.id == id })
        try context.save()
    }

    func upsert(_ outfit: Outfit) throws {
        let id = outfit.id
        if let entity = try fetchOne(FetchDescriptor<OutfitEntity>(predicate: #Predicate { $0.id == id })) {
            entity.update(from: outfit)
        } else {
            context.insert(OutfitEntity(outfit))
        }
        try context.save()
    }

    func deleteOutfit(id: UUID) throws {
        try context.delete(model: OutfitEntity.self, where: #Predicate { $0.id == id })
        try context.save()
    }

    func upsert(_ plan: PlannedOutfit) throws {
        let id = plan.id
        if let entity = try fetchOne(FetchDescriptor<PlannedOutfitEntity>(predicate: #Predicate { $0.id == id })) {
            entity.update(from: plan)
        } else {
            context.insert(PlannedOutfitEntity(plan))
        }
        try context.save()
    }

    func deletePlan(id: UUID) throws {
        try context.delete(model: PlannedOutfitEntity.self, where: #Predicate { $0.id == id })
        try context.save()
    }

    func replaceAll(with snapshot: WardrobeSnapshot) throws {
        try context.delete(model: ClothingItemEntity.self)
        try context.delete(model: OutfitEntity.self)
        try context.delete(model: PlannedOutfitEntity.self)
        snapshot.items.forEach { context.insert(ClothingItemEntity($0)) }
        snapshot.outfits.forEach { context.insert(OutfitEntity($0)) }
        snapshot.plans.forEach { context.insert(PlannedOutfitEntity($0)) }
        try context.save()
    }

    private func fetchOne<T: PersistentModel>(_ descriptor: FetchDescriptor<T>) throws -> T? {
        var descriptor = descriptor
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }
}
