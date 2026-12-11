import UIKit

/// Fake "AI recognition" for a garment photo: estimates the dominant color
/// on-device (no network) and suggests a matching palette color.
struct DetectGarmentUseCase {
    struct Detection {
        var color: GarmentColor
        var photoData: Data
    }

    /// Downscales the photo for storage and detects its main color.
    func callAsFunction(imageData: Data) async -> Detection? {
        guard let image = UIImage(data: imageData) else { return nil }
        try? await Task.sleep(for: .milliseconds(600)) // feels like thinking
        let resized = image.resized(maxDimension: 900)
        guard let jpeg = resized.jpegData(compressionQuality: 0.82) else { return nil }
        let color = dominantColor(of: resized) ?? .grey
        return Detection(color: color, photoData: jpeg)
    }

    /// Averages the center of the image, ignoring near-white background pixels.
    private func dominantColor(of image: UIImage) -> GarmentColor? {
        let side = 24
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: {
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            return format
        }())
        let small = renderer.image { _ in image.draw(in: CGRect(x: 0, y: 0, width: side, height: side)) }
        guard let cgImage = small.cgImage,
              let data = cgImage.dataProvider?.data,
              let bytes = CFDataGetBytePtr(data) else { return nil }

        let bytesPerPixel = cgImage.bitsPerPixel / 8
        var total = (r: 0.0, g: 0.0, b: 0.0, weight: 0.0)
        for y in 4..<(side - 4) {
            for x in 4..<(side - 4) {
                let offset = y * cgImage.bytesPerRow + x * bytesPerPixel
                let r = Double(bytes[offset]) / 255, g = Double(bytes[offset + 1]) / 255, b = Double(bytes[offset + 2]) / 255
                if r > 0.93 && g > 0.93 && b > 0.93 { continue } // background
                total = (total.r + r, total.g + g, total.b + b, total.weight + 1)
            }
        }
        guard total.weight > 0 else { return .white }
        return GarmentColor.nearest(red: total.r / total.weight, green: total.g / total.weight, blue: total.b / total.weight)
    }
}

extension UIImage {
    func resized(maxDimension: CGFloat) -> UIImage {
        let scale = min(1, maxDimension / max(size.width, size.height))
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: target, format: format).image { _ in draw(in: CGRect(origin: .zero, size: target)) }
    }
}
