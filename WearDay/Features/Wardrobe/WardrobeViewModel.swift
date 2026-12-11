import Foundation
import Observation

@Observable
final class WardrobeViewModel {
    enum SortOrder: String, CaseIterable, Identifiable {
        case category, newest, name, mostWorn, leastWorn
        var id: String { rawValue }
        var title: String {
            switch self {
            case .category: "Nach Kategorie"
            case .newest: "Neueste zuerst"
            case .name: "Name"
            case .mostWorn: "Am meisten getragen"
            case .leastWorn: "Am wenigsten getragen"
            }
        }
    }

    var searchText = ""
    var selectedCategory: GarmentCategory?
    var showFavoritesOnly = false
    var sortOrder: SortOrder = .category
    var isResetConfirmationPresented = false

    @ObservationIgnored let store: WardrobeStore
    @ObservationIgnored private let toggleFavoriteUseCase: ToggleItemFavoriteUseCase
    @ObservationIgnored private let deleteItemUseCase: DeleteClothingItemUseCase
    @ObservationIgnored private let resetDemoDataUseCase: ResetDemoDataUseCase

    init(store: WardrobeStore, toggleFavorite: ToggleItemFavoriteUseCase, deleteItem: DeleteClothingItemUseCase, resetDemoData: ResetDemoDataUseCase) {
        self.store = store
        self.toggleFavoriteUseCase = toggleFavorite
        self.deleteItemUseCase = deleteItem
        self.resetDemoDataUseCase = resetDemoData
    }

    var totalCount: Int { store.items.count }
    var favoriteCount: Int { store.items.filter(\.isFavorite).count }
    var neverWornCount: Int { store.items.filter { $0.wearCount == 0 }.count }

    /// Categories that actually contain items, for the filter chips.
    var categories: [GarmentCategory] {
        let present = Set(store.items.map(\.category))
        return GarmentCategory.allCases.filter(present.contains)
    }

    var filteredItems: [ClothingItem] {
        let query = searchText.trimmingCharacters(in: .whitespaces).lowercased()
        let filtered = store.items.filter { item in
            (selectedCategory == nil || item.category == selectedCategory)
                && (!showFavoritesOnly || item.isFavorite)
                && (query.isEmpty
                    || item.name.lowercased().contains(query)
                    || item.kind.displayName.lowercased().contains(query)
                    || item.color.displayName.lowercased().contains(query))
        }
        return switch sortOrder {
        case .category: filtered.sorted {
            ($0.category.sortOrder, $0.kind.displayName, $0.name) < ($1.category.sortOrder, $1.kind.displayName, $1.name)
        }
        case .newest: filtered.sorted { $0.createdAt > $1.createdAt }
        case .name: filtered.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        case .mostWorn: filtered.sorted { $0.wearCount > $1.wearCount }
        case .leastWorn: filtered.sorted { $0.wearCount < $1.wearCount }
        }
    }

    func toggleFavorite(_ item: ClothingItem) { toggleFavoriteUseCase(item.id) }
    func delete(_ item: ClothingItem) { deleteItemUseCase(item.id) }

    func resetToDemoData() {
        resetDemoDataUseCase()
        selectedCategory = nil
        searchText = ""
    }

    func clearAll() { resetDemoDataUseCase(empty: true) }
}
