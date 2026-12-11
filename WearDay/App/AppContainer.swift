import Foundation

/// Composition root: builds the services once and hands out use cases.
/// Features get everything they need from here, never by creating
/// services themselves, so implementations can be swapped in one place.
final class AppContainer {
    let store: WardrobeStore
    let photos: any PhotoStoring
    let weather: any WeatherProviding
    let stylist: any StylistEngine
    let router: AppRouter

    init(repository: any WardrobeRepository, photos: any PhotoStoring, weather: any WeatherProviding, stylist: any StylistEngine) {
        store = WardrobeStore(repository: repository)
        self.photos = photos
        self.weather = weather
        self.stylist = stylist
        router = AppRouter(features: FeatureRegistry.all.map(\.id))
    }

    // MARK: Use cases — Wardrobe

    var saveItem: SaveClothingItemUseCase { .init(store: store, photos: photos) }
    var deleteItem: DeleteClothingItemUseCase { .init(store: store, photos: photos) }
    var toggleItemFavorite: ToggleItemFavoriteUseCase { .init(store: store) }
    var detectGarment: DetectGarmentUseCase { .init() }

    // MARK: Use cases — Styling

    var generateOutfit: GenerateOutfitUseCase { .init(store: store, stylist: stylist) }
    var suggestReplacement: SuggestReplacementUseCase { .init(store: store, stylist: stylist) }
    var cycleOutfitItem: CycleOutfitItemUseCase { .init(store: store) }
    var selectOutfitItem: SelectOutfitItemUseCase { .init() }
    var addOutfitSlot: AddOutfitSlotUseCase { .init(store: store, stylist: stylist) }
    var getForecast: GetForecastUseCase { .init(weather: weather) }

    // MARK: Use cases — Outfits & planning

    var saveOutfit: SaveOutfitUseCase { .init(store: store, planOutfit: planOutfit) }
    var deleteOutfit: DeleteOutfitUseCase { .init(store: store) }
    var toggleOutfitFavorite: ToggleOutfitFavoriteUseCase { .init(store: store) }
    var planOutfit: PlanOutfitUseCase { .init(store: store) }
    var markOutfitWorn: MarkOutfitWornUseCase { .init(store: store, planOutfit: planOutfit) }

    // MARK: Use cases — Demo data

    var resetDemoData: ResetDemoDataUseCase { .init(store: store, photos: photos, weather: weather) }
}

extension AppContainer {
    private static let seededKey = "didSeedDemoData"

    /// The real app: SwiftData on disk, seeded with demo data on first launch.
    static func live() -> AppContainer {
        let repository: any WardrobeRepository = (try? SwiftDataWardrobeRepository()) ?? InMemoryWardrobeRepository()
        let container = AppContainer(repository: repository, photos: FilePhotoStore(), weather: FakeWeatherProvider(), stylist: LocalStylistEngine())
        if !UserDefaults.standard.bool(forKey: seededKey) {
            container.resetDemoData()
            UserDefaults.standard.set(true, forKey: seededKey)
        }
        return container
    }

    /// In-memory container with demo data, for SwiftUI previews.
    static func preview() -> AppContainer {
        let weather = FakeWeatherProvider()
        return AppContainer(
            repository: InMemoryWardrobeRepository(snapshot: SampleDataGenerator.makeSnapshot(weather: weather)),
            photos: InMemoryPhotoStore(),
            weather: weather,
            stylist: LocalStylistEngine(latency: .milliseconds(300))
        )
    }
}
