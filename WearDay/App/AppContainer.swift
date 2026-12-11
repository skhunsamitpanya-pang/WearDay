import Foundation

/// Composition root: builds the services once and hands out use cases.
/// Features get everything they need from here, never by creating
/// services themselves, so implementations can be swapped in one place.
final class AppContainer {
    let store: WardrobeStore
    let photos: any PhotoStoring
    let weather: any WeatherProviding
    let stylist: any StylistEngine
    let recognizer: any GarmentRecognizing
    let router: AppRouter

    init(
        repository: any WardrobeRepository,
        photos: any PhotoStoring,
        weather: any WeatherProviding,
        stylist: any StylistEngine,
        recognizer: any GarmentRecognizing
    ) {
        store = WardrobeStore(repository: repository)
        self.photos = photos
        self.weather = weather
        self.stylist = stylist
        self.recognizer = recognizer
        router = AppRouter(features: FeatureRegistry.all.map(\.id))
    }

    // MARK: Use cases — Wardrobe

    var saveItem: SaveClothingItemUseCase { .init(store: store, photos: photos) }
    var deleteItem: DeleteClothingItemUseCase { .init(store: store, photos: photos) }
    var toggleItemFavorite: ToggleItemFavoriteUseCase { .init(store: store) }
    var detectGarment: DetectGarmentUseCase { .init(recognizer: recognizer) }
    var addItemFromPhoto: AddItemFromPhotoUseCase { .init(detectGarment: detectGarment, saveItem: saveItem) }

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

    var clearWardrobe: ClearWardrobeUseCase { .init(store: store, photos: photos) }
}

extension AppContainer {
    /// Set by earlier builds that shipped a generated demo wardrobe.
    private static let legacyDemoDataKey = "didSeedDemoData"

    /// The real app: SwiftData on disk, photos on disk, on-device recognition.
    static func live() -> AppContainer {
        let repository: any WardrobeRepository = (try? SwiftDataWardrobeRepository()) ?? InMemoryWardrobeRepository()
        let container = AppContainer(
            repository: repository,
            photos: FilePhotoStore(),
            weather: FakeWeatherProvider(),
            stylist: LocalStylistEngine(),
            recognizer: VisionGarmentRecognizer()
        )
        // Installs from before real photo import still hold the demo wardrobe: wipe it once.
        if UserDefaults.standard.bool(forKey: legacyDemoDataKey) {
            container.clearWardrobe()
            UserDefaults.standard.removeObject(forKey: legacyDemoDataKey)
        }
        return container
    }

    /// Empty in-memory container for SwiftUI previews.
    static func preview() -> AppContainer {
        AppContainer(
            repository: InMemoryWardrobeRepository(),
            photos: InMemoryPhotoStore(),
            weather: FakeWeatherProvider(),
            stylist: LocalStylistEngine(latency: .milliseconds(300)),
            recognizer: VisionGarmentRecognizer()
        )
    }
}
