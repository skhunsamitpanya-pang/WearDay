import CoreImage
import Foundation
import Vision

/// On-device garment recognition with Apple's Vision framework, no network:
/// 1. lifts the garment off the background (like "Copy Subject" in Photos),
/// 2. classifies the image (shoes, bags, jeans, jackets, …),
/// 3. analyzes the silhouette for tops, pants, skirts and dresses,
/// 4. picks the dominant palette color from the garment's own pixels.
nonisolated struct VisionGarmentRecognizer: GarmentRecognizing {
    var maxAnalysisSide: CGFloat = 1600
    var maxStoredSide: CGFloat = 1000

    @concurrent
    func recognize(_ imageData: Data) async -> GarmentRecognition? {
        let context = CIContext()
        // Applies the EXIF orientation, so camera photos come out upright.
        guard let source = CIImage(data: imageData, options: [.applyOrientationProperty: true]),
              let cgImage = context.createCGImage(source.scaled(toMax: maxAnalysisSide), from: source.scaled(toMax: maxAnalysisSide).extent.integral)
        else { return nil }

        let handler = VNImageRequestHandler(cgImage: cgImage)
        let labels = classify(with: handler)
        let cutout = liftSubject(with: handler, context: context)

        // Analyze the cut-out garment, or the whole photo when lifting failed
        // (e.g. in the Simulator, which has no Neural Engine).
        guard let grid = PixelGrid(image: cutout ?? cgImage, maxSide: 96) else { return nil }
        let mask = cutout != nil ? grid.alphaMask() : grid.backgroundSeparatedMask()
        let silhouette = GarmentSilhouette(mask: mask, width: grid.width, height: grid.height)

        let fabricColor = grid.dominantColor(in: mask, among: GarmentColor.allCases.filter { $0.tone != .metallic })
        let (kind, confidence) = GarmentDetectionRules.decide(labels: labels, silhouette: silhouette, color: fabricColor)
        // Gold and silver only make sense for jewelry.
        let color = kind.defaultCategory == .jewelry ? grid.dominantColor(in: mask, among: GarmentColor.allCases) : fabricColor

        let stored = CIImage(cgImage: cutout ?? cgImage).scaled(toMax: maxStoredSide)
        let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!
        let photoData = cutout != nil
            ? context.pngRepresentation(of: stored, format: .RGBA8, colorSpace: sRGB)
            : context.jpegRepresentation(of: stored, colorSpace: sRGB, options: [kCGImageDestinationLossyCompressionQuality as CIImageRepresentationOption: 0.85])
        guard let photoData else { return nil }

        return GarmentRecognition(kind: kind, color: color, confidence: confidence, photoData: photoData, isCutout: cutout != nil)
    }

    private func classify(with handler: VNImageRequestHandler) -> [String: Double] {
        let request = VNClassifyImageRequest()
        guard (try? handler.perform([request])) != nil else { return [:] }
        return Dictionary(
            (request.results ?? []).filter { $0.confidence >= 0.05 }.map { ($0.identifier, Double($0.confidence)) },
            uniquingKeysWith: max
        )
    }

    /// The foreground subject on a transparent background, cropped to its extent.
    private func liftSubject(with handler: VNImageRequestHandler, context: CIContext) -> CGImage? {
        let request = VNGenerateForegroundInstanceMaskRequest()
        guard (try? handler.perform([request])) != nil,
              let observation = request.results?.first, !observation.allInstances.isEmpty,
              let buffer = try? observation.generateMaskedImage(ofInstances: observation.allInstances, from: handler, croppedToInstancesExtent: true)
        else { return nil }
        let image = CIImage(cvPixelBuffer: buffer)
        return context.createCGImage(image, from: image.extent)
    }
}

private nonisolated extension CIImage {
    func scaled(toMax side: CGFloat) -> CIImage {
        let scale = min(1, side / max(extent.width, extent.height))
        return scale < 1 ? transformed(by: CGAffineTransform(scaleX: scale, y: scale)) : self
    }
}

/// A small RGBA copy of an image for pixel statistics.
private nonisolated struct PixelGrid {
    let width: Int
    let height: Int
    private var bytes: [UInt8]

    init?(image: CGImage, maxSide: Int) {
        let scale = Double(maxSide) / Double(max(image.width, image.height))
        width = max(1, Int((Double(image.width) * min(scale, 1)).rounded()))
        height = max(1, Int((Double(image.height) * min(scale, 1)).rounded()))
        bytes = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = bytes.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            context.interpolationQuality = .medium
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return nil }
    }

    /// Straight (un-premultiplied) color and alpha, 0…1. Row 0 is the top.
    func pixel(_ index: Int) -> (r: Double, g: Double, b: Double, a: Double) {
        let o = index * 4
        let a = Double(bytes[o + 3]) / 255
        guard a > 0 else { return (0, 0, 0, 0) }
        return (Double(bytes[o]) / 255 / a, Double(bytes[o + 1]) / 255 / a, Double(bytes[o + 2]) / 255 / a, a)
    }

    /// Foreground of a cut-out image: its opaque pixels.
    func alphaMask() -> [Bool] {
        (0..<(width * height)).map { pixel($0).a > 0.5 }
    }

    /// Foreground of a normal photo: pixels that differ from the average border color.
    func backgroundSeparatedMask() -> [Bool] {
        var border: [Int] = []
        for x in 0..<width { border += [x, (height - 1) * width + x] }
        for y in 0..<height { border += [y * width, y * width + width - 1] }
        var sum: (r: Double, g: Double, b: Double) = (0, 0, 0)
        for index in border {
            let p = pixel(index)
            sum = (sum.r + p.r, sum.g + p.g, sum.b + p.b)
        }
        let n = Double(border.count)
        let background: (r: Double, g: Double, b: Double) = (sum.r / n, sum.g / n, sum.b / n)
        return (0..<(width * height)).map { index -> Bool in
            let p = pixel(index)
            let dr: Double = p.r - background.r
            let dg: Double = p.g - background.g
            let db: Double = p.b - background.b
            return (dr * dr + dg * dg + db * db).squareRoot() > 0.16
        }
    }

    /// The palette color most pixels of the garment are closest to.
    func dominantColor(in mask: [Bool], among palette: [GarmentColor]) -> GarmentColor {
        var votes: [GarmentColor: Int] = [:]
        for index in mask.indices where mask[index] {
            let p = pixel(index)
            votes[GarmentColor.nearest(red: p.r, green: p.g, blue: p.b, among: palette), default: 0] += 1
        }
        return votes.max { $0.value < $1.value }?.key ?? .grey
    }
}
