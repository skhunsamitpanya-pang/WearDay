import Testing
import Foundation
@testable import WearDay

/// Covers the four core outfit rules. Kept deliberately small.
struct OutfitRulesTests {
    let jeans = ClothingItem(name: "Jeans", kind: .jeans, color: .denim, createdAt: .distantPast)
    let trousers = ClothingItem(name: "Suit Trousers", kind: .trousers, color: .navy, createdAt: .now)
    let skirt = ClothingItem(name: "Skirt", kind: .skirt, color: .rose)
    let blouse = ClothingItem(name: "Blouse", kind: .blouse, color: .champagne)

    @Test func groupsSameKindTogether() {
        #expect(jeans.group == trousers.group)
        #expect(jeans.group != skirt.group)
        #expect(blouse.group == .shirt)
        #expect(OutfitRules.garmentGroup(category: .legwear, kind: .other, name: "Black Tights") == .tights)
    }

    @Test func swipingStaysInKindAndSkipsWornItems() {
        let wardrobe = [jeans, trousers, skirt]
        let row = OutfitRules.rowItems(for: jeans, in: wardrobe)
        #expect(row.map(\.id) == [jeans.id, trousers.id])

        let next = OutfitRules.nextSameKindItem(rowItems: row, currentID: jeans.id, direction: .next, outfitItemIDs: [jeans.id])
        #expect(next == trousers.id)

        let blocked = OutfitRules.nextSameKindItem(rowItems: row, currentID: jeans.id, direction: .next, outfitItemIDs: [jeans.id, trousers.id])
        #expect(blocked == jeans.id)
    }

    @Test func selectingSwapsOnlyOneSlot() {
        let slots = [OutfitSlot(category: .top, itemID: blouse.id), OutfitSlot(category: .bottom, itemID: jeans.id)]
        let swapped = OutfitRules.selectOutfitItem(slots, slotIndex: 1, newItem: skirt)
        #expect(swapped[0] == slots[0])
        #expect(swapped[1].itemID == skirt.id)

        #expect(OutfitRules.selectOutfitItem(slots, slotIndex: 1, newItem: blouse) == slots) // wrong category
    }

    @Test func headerShowsKindAndCounter() {
        #expect(OutfitRules.slotHeader(for: trousers, in: [jeans, trousers, skirt]) == "PANTS · 2/2")
    }
}
