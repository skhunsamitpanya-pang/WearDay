import Foundation
import Observation

@Observable
final class AddItemViewModel {
    /// Empty means "use the suggested name" (kind + color).
    var name = ""
    var category: GarmentCategory = .top {
        didSet { if !category.kinds.contains(kind) { kind = category.kinds.first ?? .other } }
    }
    var kind: GarmentKind = .tshirt
    var color: GarmentColor = .white
    var seasons: Set<Season> = Set(Season.allCases)
    var occasions: Set<Occasion> = [.casual]
    private(set) var photoData: Data?
    private(set) var isAnalyzing = false
    private(set) var detectionMessage: String?

    @ObservationIgnored private let saveItem: SaveClothingItemUseCase
    @ObservationIgnored private let detectGarment: DetectGarmentUseCase

    init(saveItem: SaveClothingItemUseCase, detectGarment: DetectGarmentUseCase) {
        self.saveItem = saveItem
        self.detectGarment = detectGarment
    }

    /// Item as it would be saved, used for the live preview.
    var draft: ClothingItem {
        ClothingItem(name: displayName, category: category, kind: kind, color: color, seasons: seasons, occasions: occasions)
    }

    var displayName: String { name.trimmingCharacters(in: .whitespaces).isEmpty ? autoName : name }
    var canSave: Bool { !seasons.isEmpty && !occasions.isEmpty }

    /// Kinds offered for the selected category (`.other` only for accessories).
    var kindOptions: [GarmentKind] { category.kinds }

    func toggle(_ season: Season) { seasons.formSymmetricDifference([season]) }
    func toggle(_ occasion: Occasion) { occasions.formSymmetricDifference([occasion]) }

    /// Loads a picked photo and lets the on-device "AI" guess its color.
    func usePhoto(_ data: Data) async {
        isAnalyzing = true
        defer { isAnalyzing = false }
        guard let detection = await detectGarment(imageData: data) else {
            detectionMessage = "Das Foto konnte nicht gelesen werden."
            return
        }
        photoData = detection.photoData
        color = detection.color
        detectionMessage = "Erkannte Farbe: \(detection.color.displayName). Wähle noch Kategorie und Art."
    }

    func removePhoto() {
        photoData = nil
        detectionMessage = nil
    }

    func save() {
        var item = draft
        item.createdAt = .now
        saveItem(item, photo: photoData)
    }

    private var autoName: String { "\(kind.displayName) \(color.displayName)" }
}
