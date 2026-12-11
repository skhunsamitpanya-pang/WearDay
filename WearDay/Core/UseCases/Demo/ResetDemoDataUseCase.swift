import Foundation

/// Replaces all data with freshly generated demo data (or wipes it).
struct ResetDemoDataUseCase {
    let store: WardrobeStore
    let photos: any PhotoStoring
    let weather: any WeatherProviding

    func callAsFunction(empty: Bool = false) {
        photos.deleteAll()
        store.replaceAll(with: empty ? .empty : SampleDataGenerator.makeSnapshot(weather: weather))
    }
}
