import Foundation

/// What the recognizer found in a garment photo.
nonisolated struct GarmentRecognition: Sendable {
    var kind: GarmentKind
    var color: GarmentColor
    /// 0…1: how sure the recognizer is about `kind`.
    var confidence: Double
    /// The photo to store: the garment cut out on a transparent background (PNG)
    /// when the background could be removed, otherwise the downscaled photo (JPEG).
    var photoData: Data
    var isCutout: Bool
}

/// Recognizes a garment in a photo. Runs fully on-device.
/// Swap the implementation (e.g. for a Core ML model) in `AppContainer`.
nonisolated protocol GarmentRecognizing: Sendable {
    func recognize(_ imageData: Data) async -> GarmentRecognition?
}
