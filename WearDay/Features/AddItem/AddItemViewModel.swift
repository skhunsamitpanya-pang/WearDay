import Foundation
import Observation

@Observable
final class AddItemViewModel {
    /// Empty means "use the suggested name" (color + kind).
    var name = ""
    var category: GarmentCategory = .top {
        didSet { if !category.kinds.contains(kind) { kind = category.kinds.first ?? .other } }
    }
    var kind: GarmentKind = .tshirt
    var color: GarmentColor = .white
    var seasons: Set<Season> = Set(Season.allCases)
    var occasions: Set<Occasion> = [.casual]

    /// The photo that will be stored (the cut-out garment when available).
    private(set) var photoData: Data?
    /// The original photo, shown while it is being scanned.
    private(set) var scanningPhoto: Data?
    private(set) var recognition: GarmentRecognition?
    private(set) var detectionMessage: String?
    /// The user chose to add an item without a photo.
    private(set) var isManual = false

    /// Bulk import: items added so far and how many photos were picked.
    private(set) var importedItems: [ClothingItem] = []
    private(set) var importTotal = 0
    private(set) var importFailures = 0

    var isAnalyzing: Bool { scanningPhoto != nil }
    var isImporting: Bool { importTotal > 0 }
    var isImportFinished: Bool { isImporting && importedItems.count + importFailures == importTotal }
    /// Whether the form is shown (a photo was scanned or manual entry chosen).
    var isEditing: Bool { photoData != nil || isManual || isAnalyzing }

    @ObservationIgnored private let saveItem: SaveClothingItemUseCase
    @ObservationIgnored private let detectGarment: DetectGarmentUseCase
    @ObservationIgnored private let addItemFromPhoto: AddItemFromPhotoUseCase

    init(saveItem: SaveClothingItemUseCase, detectGarment: DetectGarmentUseCase, addItemFromPhoto: AddItemFromPhotoUseCase) {
        self.saveItem = saveItem
        self.detectGarment = detectGarment
        self.addItemFromPhoto = addItemFromPhoto
    }

    /// Item as it would be saved, used for the live preview.
    var draft: ClothingItem {
        ClothingItem(name: displayName, category: category, kind: kind, color: color, seasons: seasons, occasions: occasions)
    }

    var displayName: String { name.trimmingCharacters(in: .whitespaces).isEmpty ? autoName : name }
    var canSave: Bool { isEditing && !isAnalyzing && !seasons.isEmpty && !occasions.isEmpty }

    var kindOptions: [GarmentKind] { category.kinds }

    func toggle(_ season: Season) { seasons.formSymmetricDifference([season]) }
    func toggle(_ occasion: Occasion) { occasions.formSymmetricDifference([occasion]) }

    func startManually() { isManual = true }

    /// Scans one photo and fills in the form with what was recognized.
    func scan(_ data: Data) async {
        scanningPhoto = data
        detectionMessage = nil
        defer { scanningPhoto = nil }
        async let minimumDuration: Void? = try? Task.sleep(for: .milliseconds(1200)) // let the scan animation play
        let result = await detectGarment(imageData: data)
        _ = await minimumDuration

        guard let result else {
            detectionMessage = "The photo couldn't be read. Try another one."
            return
        }
        recognition = result
        photoData = result.photoData
        category = result.kind.defaultCategory
        kind = result.kind
        color = result.color
        seasons = GarmentDefaults.seasons(for: result.kind)
        occasions = GarmentDefaults.occasions(for: result.kind)
        name = ""
        let found = "\(result.color.displayName) \(result.kind.displayName.lowercased())"
        detectionMessage = result.confidence >= 0.5
            ? "Recognized: \(found). Change anything that's off below."
            : "This might be a \(found), but I'm not sure. Please check type and color below."
    }

    /// Scans several photos and adds each one straight to the wardrobe.
    func importPhotos(_ photos: [Data]) async {
        importedItems = []
        importFailures = 0
        importTotal = photos.count
        for data in photos {
            if let item = await addItemFromPhoto(imageData: data) {
                importedItems.append(item)
            } else {
                importFailures += 1
            }
        }
    }

    func removePhoto() {
        photoData = nil
        recognition = nil
        detectionMessage = nil
    }

    func save() {
        var item = draft
        item.createdAt = .now
        saveItem(item, photo: photoData)
    }

    private var autoName: String { "\(color.displayName) \(kind.displayName)" }
}
