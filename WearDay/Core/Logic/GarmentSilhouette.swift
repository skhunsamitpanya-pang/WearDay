import Foundation

/// Shape features of a garment's foreground mask, used to tell tops,
/// pants, skirts and dresses apart (Apple's built-in classifier has no
/// labels for those). Works best on flat-lays or hanging garments in
/// front of a plain background.
nonisolated struct GarmentSilhouette: Sendable {
    /// Height / width of the garment's bounding box.
    var aspect: Double
    /// Share of the lowest rows that split into two parts (pant legs).
    var legs: Double
    /// Share of the middle rows that split into three parts (sleeves beside the body).
    var sleeves: Double
    /// Width of the shoulder area relative to the lower body (short sleeves stick out).
    var shoulderRatio: Double
    /// Width of the hem relative to the waist or neckline.
    var flare: Double

    /// Analyzes a row-major foreground mask.
    init?(mask: [Bool], width: Int, height: Int) {
        guard width > 4, height > 4, mask.count == width * height else { return nil }

        // Bounding box from projections, ignoring stray pixels.
        let rowCounts = (0..<height).map { y in (0..<width).count { mask[y * width + $0] } }
        let colCounts = (0..<width).map { x in (0..<height).count { mask[$0 * width + x] } }
        let rowThreshold = max(1, width / 25), colThreshold = max(1, height / 25)
        guard let minY = rowCounts.firstIndex(where: { $0 >= rowThreshold }),
              let maxY = rowCounts.lastIndex(where: { $0 >= rowThreshold }),
              let minX = colCounts.firstIndex(where: { $0 >= colThreshold }),
              let maxX = colCounts.lastIndex(where: { $0 >= colThreshold }) else { return nil }
        let boxWidth = maxX - minX + 1

        // Per row: number of separate parts and the span they cover.
        struct Row { var parts: Int; var span: Double }
        let rows: [Row] = (minY...maxY).map { y in
            var parts = 0, gap = 2, first: Int?, last = 0, runLength = 0
            for x in minX...maxX {
                if mask[y * width + x] {
                    if gap > 1 { runLength = 0 }
                    runLength += 1
                    if runLength == 2 { parts += 1 } // runs of 1 pixel are noise
                    first = first ?? x
                    last = x
                    gap = 0
                } else {
                    gap += 1
                }
            }
            let span = first.map { Double(last - $0 + 1) / Double(boxWidth) } ?? 0
            return Row(parts: parts, span: span)
        }

        // Skip thin rows at the ends (hanger hooks, straps, laces).
        guard let start = rows.firstIndex(where: { $0.span >= 0.3 }),
              let end = rows.lastIndex(where: { $0.span >= 0.3 }), end - start >= 4 else { return nil }
        let body = Array(rows[start...end])

        func band(_ from: Double, _ to: Double) -> ArraySlice<Row> {
            let lower = min(body.count - 1, Int(from * Double(body.count)))
            let upper = max(lower + 1, min(body.count, Int(to * Double(body.count))))
            return body[lower..<upper]
        }
        func share(_ rows: ArraySlice<Row>, _ predicate: (Row) -> Bool) -> Double {
            Double(rows.count(where: predicate)) / Double(max(rows.count, 1))
        }
        func meanSpan(_ rows: ArraySlice<Row>) -> Double {
            max(0.01, rows.map(\.span).reduce(0, +) / Double(max(rows.count, 1)))
        }

        aspect = Double(body.count) / Double(boxWidth)
        legs = share(band(0.78, 0.98)) { $0.parts == 2 }
        sleeves = share(band(0.45, 0.8)) { $0.parts >= 3 }
        shoulderRatio = meanSpan(band(0.12, 0.35)) / meanSpan(band(0.6, 0.9))
        flare = meanSpan(band(0.88, 1)) / meanSpan(band(0, 0.12))
    }

    /// Best guess for a garment body from its shape alone.
    var guess: (kind: GarmentKind, confidence: Double) {
        // Long sleeves beside the body also split the hem rows, so check them before legs.
        if sleeves > 0.3 { return (.sweater, 0.6) }
        if legs > 0.45 { return aspect > 1.1 ? (.trousers, 0.7) : (.shorts, 0.65) }
        if flare > 1.35 && shoulderRatio < 1.1 {
            if aspect >= 1.55 || flare >= 1.8 && aspect >= 1.2 { return (.dress, 0.6) }
            return aspect >= 1.2 ? (.top, 0.45) : (.skirt, 0.65)
        }
        if aspect > 1.75 { return (.dress, 0.5) }
        if shoulderRatio > 1.25 { return aspect < 0.65 ? (.sweater, 0.55) : (.tshirt, 0.6) }
        return (.top, 0.3)
    }
}
