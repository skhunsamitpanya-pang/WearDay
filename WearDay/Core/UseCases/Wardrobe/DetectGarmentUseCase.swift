import Foundation

/// Recognizes kind and color of a garment photo, on-device.
struct DetectGarmentUseCase {
    let recognizer: any GarmentRecognizing

    func callAsFunction(imageData: Data) async -> GarmentRecognition? {
        await recognizer.recognize(imageData)
    }
}
