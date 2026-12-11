import Foundation

/// Turns classifier labels and shape features into a garment kind.
/// Pure logic: no Vision, so it is easy to tune.
nonisolated enum GarmentDetectionRules {
    /// Labels of Apple's on-device image classifier that name a garment.
    static let labelKinds: [String: GarmentKind] = [
        "jeans": .jeans,
        "high_heel": .heels, "sandal": .sandals, "loafer": .flats,
        "boot": .boots, "ski_boot": .boots, "sneaker": .sneakers,
        "purse": .bag, "bag": .bag, "backpack": .bag, "wallet": .bag,
        "sunglasses": .sunglasses, "eyeglasses": .sunglasses,
        "watch": .watch, "jewelry": .necklace,
        "scarf": .scarf, "sock": .tights,
        "hat": .hat, "baseball_hat": .hat, "beanie": .hat, "sunhat": .hat, "cowboy_hat": .hat,
        "glove": .other, "mitten": .other, "necktie": .other, "bowtie": .other,
        "gown": .dress, "wedding_dress": .dress, "kimono": .dress,
        "hoodie": .sweater, "suit": .blazer, "lab_coat": .coat, "jacket": .jacket,
    ]

    static func decide(labels: [String: Double], silhouette: GarmentSilhouette?, color: GarmentColor) -> (kind: GarmentKind, confidence: Double) {
        // 1. A specific label wins.
        let named = labels
            .compactMap { label, score in labelKinds[label].map { (kind: $0, score: score) } }
            .filter { $0.score >= 0.15 }
            .max { $0.score < $1.score }
        if let named {
            var kind = named.kind
            if kind == .jeans, let silhouette, silhouette.legs > 0.45, silhouette.aspect <= 1.2 { kind = .shorts }
            if kind == .jacket, let silhouette, silhouette.aspect > 1.45 { kind = .coat }
            return (kind, min(0.95, 0.5 + named.score / 2))
        }

        // 2. Generic footwear: tall shapes are boots.
        if max(labels["shoes"] ?? 0, labels["footwear"] ?? 0) >= 0.2 {
            return ((silhouette?.aspect ?? 0) > 0.9 ? .boots : .sneakers, 0.5)
        }

        // 3. Tops, pants, skirts and dresses by shape.
        guard let silhouette else { return (.top, 0.2) }
        var (kind, confidence) = silhouette.guess
        if kind == .trousers, [.denim, .lightBlue].contains(color) { kind = .jeans }
        if max(labels["clothing"] ?? 0, labels["textile"] ?? 0) < 0.1 { confidence *= 0.8 }
        return (kind, confidence)
    }
}

/// Sensible starting values for a newly detected item; the user can change them.
nonisolated enum GarmentDefaults {
    static func seasons(for kind: GarmentKind) -> Set<Season> {
        switch kind {
        case .coat, .boots, .scarf: [.autumn, .winter]
        case .sweater, .tights: [.autumn, .winter, .spring]
        case .shorts, .sandals, .sunglasses: [.spring, .summer]
        case .tshirt, .top: [.spring, .summer, .autumn]
        default: Set(Season.allCases)
        }
    }

    static func occasions(for kind: GarmentKind) -> Set<Occasion> {
        switch kind {
        case .blazer, .shirt, .blouse, .trousers, .flats: [.casual, .office]
        case .heels: [.office, .evening]
        case .dress: [.casual, .evening]
        case .necklace, .earrings, .bracelet, .ring, .watch, .bag, .coat: Set(Occasion.allCases)
        default: [.casual]
        }
    }
}

extension ClothingItem {
    /// A new item prefilled from a recognized photo.
    nonisolated init(recognition: GarmentRecognition) {
        self.init(
            name: "\(recognition.color.displayName) \(recognition.kind.displayName)",
            kind: recognition.kind,
            color: recognition.color,
            seasons: GarmentDefaults.seasons(for: recognition.kind),
            occasions: GarmentDefaults.occasions(for: recognition.kind)
        )
    }
}
