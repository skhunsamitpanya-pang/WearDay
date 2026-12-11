import Foundation

nonisolated struct OutfitSuggestion: Sendable {
    var slots: [OutfitSlot]
    var reason: String
}

nonisolated struct ReplacementSuggestion: Sendable {
    var item: ClothingItem
    var reason: String
}

/// The "AI stylist". Swap the implementation to plug in a real model later.
protocol StylistEngine: AnyObject {
    func generateOutfit(context: StylingContext, wardrobe: [ClothingItem]) async -> OutfitSuggestion
    func suggestReplacement(for slot: OutfitSlot, in slots: [OutfitSlot], context: StylingContext, wardrobe: [ClothingItem]) async -> ReplacementSuggestion?
    func bestItem(in category: GarmentCategory, excluding: Set<UUID>, alongside: [ClothingItem], context: StylingContext, wardrobe: [ClothingItem]) -> ClothingItem?
}

/// Offline stylist built on `StyleScoring` heuristics with a little randomness.
/// A short artificial delay makes it feel like it is thinking.
final class LocalStylistEngine: StylistEngine {
    private var rng: SeededGenerator
    private let latency: Duration

    init(seed: UInt64 = .random(in: 0...UInt64.max), latency: Duration = .milliseconds(700)) {
        rng = SeededGenerator(seed: seed)
        self.latency = latency
    }

    func generateOutfit(context: StylingContext, wardrobe: [ClothingItem]) async -> OutfitSuggestion {
        await think()
        return composeOutfit(context: context, wardrobe: wardrobe)
    }

    func suggestReplacement(for slot: OutfitSlot, in slots: [OutfitSlot], context: StylingContext, wardrobe: [ClothingItem]) async -> ReplacementSuggestion? {
        await think()
        let byID = Dictionary(wardrobe.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        guard let current = byID[slot.itemID] else { return nil }
        let others = slots.filter { $0.id != slot.id }.compactMap { byID[$0.itemID] }
        let taken = Set(slots.map(\.itemID))
        let candidates = wardrobe.filter { $0.category == slot.category && !taken.contains($0.id) }
        // Prefer the same kind ("eine andere Bluse"), but allow the whole category.
        guard let pick = choose(from: candidates, alongside: others, context: context, bonus: { $0.group == current.group ? 0.8 : 0 }) else { return nil }

        let anchor = others.first { $0.category.isPrimary && $0.category != pick.category } ?? others.first
        var reason = "\(pick.name) statt \(current.name)"
        if let anchor { reason += ": \(StyleScoring.harmonyPhrase(pick, with: anchor))" }
        reason += " – \(StyleScoring.weatherPhrase(for: context))."
        return ReplacementSuggestion(item: pick, reason: reason)
    }

    func bestItem(in category: GarmentCategory, excluding: Set<UUID>, alongside: [ClothingItem], context: StylingContext, wardrobe: [ClothingItem]) -> ClothingItem? {
        choose(from: wardrobe.filter { $0.category == category && !excluding.contains($0.id) }, alongside: alongside, context: context)
    }

    /// Synchronous core, also used to generate demo outfits.
    func composeOutfit(context: StylingContext, wardrobe: [ClothingItem]) -> OutfitSuggestion {
        let temperature = context.weather.temperature
        var chosen: [ClothingItem] = []
        var slots: [OutfitSlot] = []

        @discardableResult
        func pick(_ category: GarmentCategory, where filter: (ClothingItem) -> Bool = { _ in true }) -> ClothingItem? {
            let candidates = wardrobe.filter { $0.category == category && filter($0) && !chosen.contains($0) }
            guard let item = choose(from: candidates, alongside: chosen, context: context) else { return nil }
            chosen.append(item)
            slots.append(OutfitSlot(category: category, itemID: item.id))
            return item
        }

        let dressChance = switch context.occasion {
        case .evening: 0.5
        case .office: 0.3
        case .casual: 0.25
        }
        var showsLegs = false
        if temperature >= 3, wardrobe.contains(where: { $0.category == .dress }), rng.chance(dressChance), pick(.dress) != nil {
            showsLegs = true
        } else {
            pick(.top)
            let bottom = pick(.bottom) { temperature >= 21 || $0.kind != .shorts }
            showsLegs = bottom?.kind == .skirt
        }
        if showsLegs && temperature < 13 { pick(.legwear) }
        pick(.shoes)
        if temperature < 17 { pick(.outerwear) }
        if rng.chance(0.75) { pick(.bag) }
        if rng.chance(context.occasion == .evening ? 0.9 : 0.55) {
            pick(.jewelry) { $0.kind == .earrings || $0.kind == .necklace }
        }
        if temperature < 7, rng.chance(0.6) {
            pick(.accessory) { $0.kind == .scarf }
        } else if temperature > 18, context.weather.condition == .sunny, rng.chance(0.5) {
            pick(.accessory) { $0.kind == .sunglasses }
        }

        slots.sort { $0.category.sortOrder < $1.category.sortOrder }
        return OutfitSuggestion(slots: slots, reason: reason(for: chosen, context: context))
    }

    // MARK: - Private

    private func think() async {
        guard latency > .zero else { return }
        try? await Task.sleep(for: latency)
    }

    /// Picks among the three best candidates (weighted), so results vary.
    private func choose(
        from candidates: [ClothingItem],
        alongside chosen: [ClothingItem],
        context: StylingContext,
        bonus: (ClothingItem) -> Double = { _ in 0 }
    ) -> ClothingItem? {
        let ranked = candidates
            .map { ($0, StyleScoring.score($0, alongside: chosen, context: context) + bonus($0) + Double.random(in: 0..<0.9, using: &rng)) }
            .sorted { $0.1 > $1.1 }
            .prefix(3)
            .map(\.0)
        guard !ranked.isEmpty else { return nil }
        let roll = Double.random(in: 0..<1, using: &rng)
        let index = roll < 0.6 ? 0 : roll < 0.85 ? 1 : 2
        return ranked[min(index, ranked.count - 1)]
    }

    private func reason(for items: [ClothingItem], context: StylingContext) -> String {
        let intro = "Für \(context.occasion.phrase) bei \(context.weather.temperature)°C und \(context.weather.condition.displayName)"
        if let dress = items.first(where: { $0.category == .dress }) {
            return "\(intro): \(dress.name) als Hauptdarstellerin – \(StyleScoring.weatherPhrase(for: context))."
        }
        guard let top = items.first(where: { $0.category == .top }),
              let bottom = items.first(where: { $0.category == .bottom }) else {
            return "\(intro) habe ich dir einen Look zusammengestellt."
        }
        return "\(intro): \(top.name) zu \(bottom.name) – \(StyleScoring.harmonyPhrase(top, with: bottom))."
    }
}
