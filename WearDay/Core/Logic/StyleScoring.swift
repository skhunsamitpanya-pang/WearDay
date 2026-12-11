import Foundation

/// Heuristics the local "AI" stylist uses to rank garments. Pure and offline.
nonisolated enum StyleScoring {
    /// How well two colors go together, roughly -0.5…1.5.
    static func harmony(_ a: GarmentColor, _ b: GarmentColor) -> Double {
        switch (a.tone, b.tone) {
        case (.metallic, _), (_, .metallic): return 0.6
        case (.neutral, .neutral): return a == b && a != .denim ? 0.5 : 1.2
        case (.neutral, _), (_, .neutral): return 1.0
        case let (x, y) where x == y: return a == b ? 0.2 : 0.8
        case (.earthy, .warm), (.warm, .earthy): return 0.5
        case (.earthy, .cool), (.cool, .earthy): return 0.4
        default: return -0.4
        }
    }

    /// Bonus or penalty for a kind given the weather.
    static func weatherFit(_ kind: GarmentKind, temperature t: Int, condition: WeatherCondition) -> Double {
        switch kind {
        case .sweater: return t < 13 ? 1.2 : t > 21 ? -2 : 0
        case .tshirt, .top: return t > 20 ? 0.8 : t < 8 ? -1 : 0
        case .shorts: return t >= 22 ? 1 : -4
        case .coat: return t < 9 ? 1.6 : t > 15 ? -2 : 0
        case .jacket, .blazer: return (8...17).contains(t) ? 0.8 : 0
        case .boots: return t < 10 ? 1.3 : t > 20 ? -1.5 : 0
        case .sandals: return t > 22 ? 1.3 : t < 16 ? -4 : -0.5
        case .sneakers: return condition == .snow ? -1 : (10...24).contains(t) ? 0.4 : 0
        case .tights: return t < 13 ? 1 : -2
        case .scarf: return t < 8 ? 1 : -2
        case .sunglasses: return condition == .sunny ? 1 : -1.5
        default: return 0
        }
    }

    /// Kinds that typically suit an occasion.
    static func occasionFit(_ kind: GarmentKind, occasion: Occasion) -> Double {
        let typical: Set<GarmentKind> = switch occasion {
        case .casual: [.tshirt, .sweater, .jeans, .sneakers, .shorts, .flats]
        case .office: [.blouse, .shirt, .trousers, .blazer, .flats, .heels, .boots]
        case .evening: [.top, .blouse, .dress, .skirt, .heels, .earrings, .necklace]
        }
        return typical.contains(kind) ? 0.6 : 0
    }

    /// Total score of an item next to already chosen items, without randomness.
    static func score(_ item: ClothingItem, alongside chosen: [ClothingItem], context: StylingContext) -> Double {
        let temperature = context.weather.temperature
        var score = 0.0
        score += item.occasions.contains(context.occasion) ? 2 : -1.5
        score += item.seasons.isDisjoint(with: Season.suitable(forTemperature: temperature)) ? -1.2 : 1.2
        score += weatherFit(item.kind, temperature: temperature, condition: context.weather.condition)
        score += occasionFit(item.kind, occasion: context.occasion)
        if !chosen.isEmpty {
            score += chosen.map { harmony(item.color, $0.color) }.reduce(0, +) / Double(chosen.count) * 1.5
        }
        score += max(0, 1 - Double(item.wearCount) / 20) * 0.5 // give rarely worn pieces a chance
        score += item.isFavorite ? 0.4 : 0
        return score
    }

    /// Short German phrase describing how two items work together.
    static func harmonyPhrase(_ item: ClothingItem, with other: ClothingItem) -> String {
        let value = harmony(item.color, other.color)
        if item.color.tone == .neutral && other.color.tone == .neutral { return "ein zeitloses Duo in ruhigen Tönen" }
        if value >= 1 { return "\(other.color.displayName) bringt \(item.color.displayName) wunderschön zur Geltung" }
        if value >= 0.5 { return "die Farben harmonieren sanft miteinander" }
        return "ein mutiger Farbkontrast"
    }

    static func weatherPhrase(for context: StylingContext) -> String {
        let t = context.weather.temperature
        return switch t {
        case ..<5: "warm eingepackt für \(t)°C"
        case 5..<14: "angenehm für \(t)°C"
        case 14..<22: "perfekt für \(t)°C"
        default: "luftig genug für \(t)°C"
        }
    }
}
