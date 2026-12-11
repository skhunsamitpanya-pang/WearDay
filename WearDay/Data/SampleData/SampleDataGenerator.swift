import Foundation

/// Generates the local demo wardrobe: ~70 curated pieces, outfits composed by
/// the local stylist, and a few calendar entries around today.
/// Seeded, so every installation starts with the same data.
enum SampleDataGenerator {
    static func makeSnapshot(referenceDate: Date = .now, seed: UInt64 = 2026, weather: any WeatherProviding) -> WardrobeSnapshot {
        var rng = SeededGenerator(seed: seed)
        let calendar = Calendar.wearDay
        let today = calendar.startOfDay(for: referenceDate)

        let items: [ClothingItem] = templates.enumerated().map { index, template in
            let wearCount = Int.random(in: 0...26, using: &rng)
            return ClothingItem(
                id: rng.uuid(),
                name: template.name,
                kind: template.kind,
                color: template.color,
                seasons: template.seasons,
                occasions: template.occasions,
                isFavorite: rng.chance(0.2),
                wearCount: wearCount,
                lastWornAt: wearCount == 0 ? nil : calendar.date(byAdding: .day, value: -Int.random(in: 1...60, using: &rng), to: today),
                createdAt: calendar.date(byAdding: .day, value: -(templates.count - index) * 3, to: today) ?? today
            )
        }

        let stylist = LocalStylistEngine(seed: seed, latency: .zero)
        let outfits: [Outfit] = looks.enumerated().map { index, look in
            let day = calendar.date(byAdding: .day, value: look.dayOffset, to: today) ?? today
            let context = StylingContext(date: day, weather: weather.forecast(for: day), occasion: look.occasion)
            return Outfit(
                id: rng.uuid(),
                name: look.name,
                occasion: look.occasion,
                slots: stylist.composeOutfit(context: context, wardrobe: items).slots,
                createdAt: calendar.date(byAdding: .day, value: -index * 2 - 1, to: today) ?? today,
                isFavorite: index % 3 == 0
            )
        }

        let plans: [PlannedOutfit] = looks.enumerated().compactMap { index, look in
            guard look.dayOffset != 0, let day = calendar.date(byAdding: .day, value: look.dayOffset, to: today) else { return nil }
            return PlannedOutfit(id: rng.uuid(), day: day, outfitID: outfits[index].id, isWorn: look.dayOffset < 0)
        }

        return WardrobeSnapshot(items: items, outfits: outfits, plans: plans)
    }

    // MARK: - Templates

    private struct Template {
        let name: String
        let kind: GarmentKind
        let color: GarmentColor
        let seasons: Set<Season>
        let occasions: Set<Occasion>
    }

    private struct Look {
        let name: String
        let occasion: Occasion
        /// Days relative to today the look is planned for (0 = not planned).
        let dayOffset: Int
    }

    private static let all = Set(Season.allCases)
    private static let warm: Set<Season> = [.spring, .summer]
    private static let mild: Set<Season> = [.spring, .summer, .autumn]
    private static let cold: Set<Season> = [.autumn, .winter]
    private static let transition: Set<Season> = [.spring, .autumn]
    private static let anyOccasion = Set(Occasion.allCases)

    private static let templates: [Template] = [
        // Tops
        Template(name: "Basic T-Shirt Weiss", kind: .tshirt, color: .white, seasons: mild, occasions: [.casual]),
        Template(name: "Streifen-Shirt Marine", kind: .tshirt, color: .navy, seasons: mild, occasions: [.casual]),
        Template(name: "Oversize T-Shirt Salbei", kind: .tshirt, color: .sage, seasons: warm, occasions: [.casual]),
        Template(name: "Rippshirt Schwarz", kind: .tshirt, color: .black, seasons: all, occasions: [.casual, .evening]),
        Template(name: "Kaschmir-Pullover Camel", kind: .sweater, color: .camel, seasons: cold, occasions: [.casual, .office]),
        Template(name: "Grobstrick-Pullover Creme", kind: .sweater, color: .cream, seasons: cold, occasions: [.casual]),
        Template(name: "Rollkragen Schwarz", kind: .sweater, color: .black, seasons: cold, occasions: [.office, .evening]),
        Template(name: "Cardigan Rosé", kind: .sweater, color: .rose, seasons: transition, occasions: [.casual, .office]),
        Template(name: "Seidenbluse Champagner", kind: .blouse, color: .champagne, seasons: all, occasions: [.office, .evening]),
        Template(name: "Rüschenbluse Bordeaux", kind: .blouse, color: .burgundy, seasons: cold, occasions: [.office, .evening]),
        Template(name: "Oxford-Hemd Hellblau", kind: .shirt, color: .lightBlue, seasons: all, occasions: [.office, .casual]),
        Template(name: "Leinenhemd Weiss", kind: .shirt, color: .white, seasons: warm, occasions: [.casual, .office]),
        Template(name: "Satin-Top Beere", kind: .top, color: .berry, seasons: mild, occasions: [.evening]),
        Template(name: "Spitzen-Top Schwarz", kind: .top, color: .black, seasons: all, occasions: [.evening]),
        Template(name: "Tanktop Creme", kind: .top, color: .cream, seasons: warm, occasions: [.casual]),
        // Bottoms
        Template(name: "Wide-Leg Jeans Hellblau", kind: .jeans, color: .lightBlue, seasons: all, occasions: [.casual]),
        Template(name: "Straight Jeans Denim", kind: .jeans, color: .denim, seasons: all, occasions: [.casual, .office]),
        Template(name: "Mom Jeans Schwarz", kind: .jeans, color: .black, seasons: all, occasions: [.casual, .evening]),
        Template(name: "Bundfaltenhose Beige", kind: .trousers, color: .beige, seasons: all, occasions: [.office, .casual]),
        Template(name: "Anzughose Marine", kind: .trousers, color: .navy, seasons: all, occasions: [.office, .evening]),
        Template(name: "Leinenhose Creme", kind: .trousers, color: .cream, seasons: warm, occasions: [.casual]),
        Template(name: "Cordhose Braun", kind: .trousers, color: .brown, seasons: cold, occasions: [.casual]),
        Template(name: "Plisseerock Rosé", kind: .skirt, color: .rose, seasons: mild, occasions: [.office, .evening, .casual]),
        Template(name: "Satin-Midirock Champagner", kind: .skirt, color: .champagne, seasons: all, occasions: [.evening]),
        Template(name: "Jeansrock Denim", kind: .skirt, color: .denim, seasons: warm, occasions: [.casual]),
        Template(name: "Wollrock Grau", kind: .skirt, color: .grey, seasons: cold, occasions: [.office]),
        Template(name: "Leinenshorts Salbei", kind: .shorts, color: .sage, seasons: [.summer], occasions: [.casual]),
        Template(name: "Jeansshorts Hellblau", kind: .shorts, color: .lightBlue, seasons: [.summer], occasions: [.casual]),
        // Dresses
        Template(name: "Wickelkleid Bordeaux", kind: .dress, color: .burgundy, seasons: [.autumn, .winter, .spring], occasions: [.evening, .office]),
        Template(name: "Sommerkleid Lavendel", kind: .dress, color: .lavender, seasons: warm, occasions: [.casual]),
        Template(name: "Etuikleid Schwarz", kind: .dress, color: .black, seasons: all, occasions: [.office, .evening]),
        Template(name: "Strickkleid Camel", kind: .dress, color: .camel, seasons: cold, occasions: [.casual, .office]),
        Template(name: "Slipdress Champagner", kind: .dress, color: .champagne, seasons: warm, occasions: [.evening]),
        // Outerwear
        Template(name: "Trenchcoat Beige", kind: .coat, color: .beige, seasons: transition, occasions: anyOccasion),
        Template(name: "Wollmantel Camel", kind: .coat, color: .camel, seasons: [.winter], occasions: anyOccasion),
        Template(name: "Daunenmantel Marine", kind: .coat, color: .navy, seasons: [.winter], occasions: [.casual]),
        Template(name: "Lederjacke Schwarz", kind: .jacket, color: .black, seasons: transition, occasions: [.casual, .evening]),
        Template(name: "Jeansjacke Denim", kind: .jacket, color: .denim, seasons: warm, occasions: [.casual]),
        Template(name: "Steppjacke Olive", kind: .jacket, color: .olive, seasons: cold, occasions: [.casual]),
        Template(name: "Blazer Rosé", kind: .blazer, color: .rose, seasons: mild, occasions: [.office, .evening]),
        Template(name: "Blazer Schwarz", kind: .blazer, color: .black, seasons: all, occasions: [.office, .evening]),
        // Legwear
        Template(name: "Feinstrumpfhose Schwarz", kind: .tights, color: .black, seasons: cold, occasions: anyOccasion),
        Template(name: "Strumpfhose Nude", kind: .tights, color: .nude, seasons: transition, occasions: [.office, .evening]),
        Template(name: "Wollstrumpfhose Bordeaux", kind: .tights, color: .burgundy, seasons: [.winter], occasions: [.casual, .office]),
        // Shoes
        Template(name: "Weisse Sneaker", kind: .sneakers, color: .white, seasons: mild, occasions: [.casual]),
        Template(name: "Retro-Sneaker Beige", kind: .sneakers, color: .beige, seasons: all, occasions: [.casual]),
        Template(name: "Chelsea Boots Braun", kind: .boots, color: .brown, seasons: cold, occasions: [.casual, .office]),
        Template(name: "Overknee-Stiefel Schwarz", kind: .boots, color: .black, seasons: [.winter], occasions: [.evening, .casual]),
        Template(name: "Pumps Nude", kind: .heels, color: .nude, seasons: all, occasions: [.office, .evening]),
        Template(name: "Riemchen-Heels Gold", kind: .heels, color: .gold, seasons: mild, occasions: [.evening]),
        Template(name: "Slingbacks Schwarz", kind: .heels, color: .black, seasons: all, occasions: [.office, .evening]),
        Template(name: "Leder Loafer Nude", kind: .flats, color: .nude, seasons: all, occasions: [.office, .casual]),
        Template(name: "Ballerinas Bordeaux", kind: .flats, color: .burgundy, seasons: mild, occasions: [.casual, .office]),
        Template(name: "Ledersandalen Camel", kind: .sandals, color: .camel, seasons: [.summer], occasions: [.casual]),
        // Bags
        Template(name: "Shopper Cognac", kind: .bag, color: .camel, seasons: all, occasions: [.casual, .office]),
        Template(name: "Clutch Gold", kind: .bag, color: .gold, seasons: all, occasions: [.evening]),
        Template(name: "Mini Bag Rosé", kind: .bag, color: .rose, seasons: all, occasions: [.casual, .evening]),
        Template(name: "Umhängetasche Schwarz", kind: .bag, color: .black, seasons: all, occasions: anyOccasion),
        // Jewelry
        Template(name: "Perlenkette", kind: .necklace, color: .cream, seasons: all, occasions: [.office, .evening]),
        Template(name: "Feine Goldkette", kind: .necklace, color: .gold, seasons: all, occasions: anyOccasion),
        Template(name: "Creolen Gold", kind: .earrings, color: .gold, seasons: all, occasions: anyOccasion),
        Template(name: "Perlenohrringe", kind: .earrings, color: .cream, seasons: all, occasions: [.office, .evening]),
        Template(name: "Statement-Ohrringe Beere", kind: .earrings, color: .berry, seasons: all, occasions: [.evening]),
        Template(name: "Armreif Silber", kind: .bracelet, color: .silver, seasons: all, occasions: anyOccasion),
        Template(name: "Siegelring Gold", kind: .ring, color: .gold, seasons: all, occasions: anyOccasion),
        Template(name: "Uhr Silber", kind: .watch, color: .silver, seasons: all, occasions: [.office, .casual]),
        // Accessories
        Template(name: "Ledergürtel Schwarz", kind: .belt, color: .black, seasons: all, occasions: anyOccasion),
        Template(name: "Taillengürtel Camel", kind: .belt, color: .camel, seasons: all, occasions: [.office, .casual]),
        Template(name: "Kaschmirschal Grau", kind: .scarf, color: .grey, seasons: [.winter], occasions: anyOccasion),
        Template(name: "Wollschal Bordeaux", kind: .scarf, color: .burgundy, seasons: cold, occasions: [.casual]),
        Template(name: "Seidentuch Rosé", kind: .scarf, color: .rose, seasons: warm, occasions: [.office, .evening]),
        Template(name: "Strohhut", kind: .hat, color: .beige, seasons: [.summer], occasions: [.casual]),
        Template(name: "Sonnenbrille Cat-Eye", kind: .sunglasses, color: .black, seasons: warm, occasions: [.casual]),
        Template(name: "Haarschleife Satin", kind: .hairAccessory, color: .champagne, seasons: all, occasions: [.evening, .casual]),
    ]

    private static let looks: [Look] = [
        Look(name: "Büro-Klassiker", occasion: .office, dayOffset: 3),
        Look(name: "Sonntagsbrunch", occasion: .casual, dayOffset: 2),
        Look(name: "Date Night", occasion: .evening, dayOffset: 1),
        Look(name: "Winterspaziergang", occasion: .casual, dayOffset: -1),
        Look(name: "Casual Friday", occasion: .office, dayOffset: -2),
        Look(name: "Galerie-Besuch", occasion: .casual, dayOffset: 6),
        Look(name: "Café mit Freundinnen", occasion: .casual, dayOffset: 0),
        Look(name: "Weihnachtsessen", occasion: .evening, dayOffset: 13),
        Look(name: "Kundentermin", occasion: .office, dayOffset: 4),
        Look(name: "Theaterabend", occasion: .evening, dayOffset: -4),
    ]
}
