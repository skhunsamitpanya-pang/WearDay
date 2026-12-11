import Foundation
import Observation

@Observable
final class StylistViewModel {
    struct Tip: Identifiable, Equatable {
        let id = UUID()
        let text: String
        var symbol = "sparkles"
    }

    struct PickerRequest: Identifiable {
        let slotID: UUID
        let category: GarmentCategory
        var id: UUID { slotID }
    }

    // MARK: State

    private(set) var date: Date
    private(set) var occasion: Occasion = .casual
    private(set) var slots: [OutfitSlot] = []
    /// Direction of the last change per slot, for the push animation.
    private(set) var directions: [UUID: StepDirection] = [:]
    private(set) var isGenerating = false
    private(set) var replacingSlotID: UUID?
    /// Set when the board shows a saved outfit, so saving updates it.
    private(set) var sourceOutfitID: UUID?
    var tip: Tip?
    var pickerRequest: PickerRequest?
    var isSaveSheetPresented = false

    // MARK: Dependencies

    @ObservationIgnored private let store: WardrobeStore
    @ObservationIgnored private let generateOutfit: GenerateOutfitUseCase
    @ObservationIgnored private let suggestReplacement: SuggestReplacementUseCase
    @ObservationIgnored private let cycleOutfitItem: CycleOutfitItemUseCase
    @ObservationIgnored private let selectOutfitItem: SelectOutfitItemUseCase
    @ObservationIgnored private let addOutfitSlot: AddOutfitSlotUseCase
    @ObservationIgnored private let saveOutfit: SaveOutfitUseCase
    @ObservationIgnored private let getForecast: GetForecastUseCase
    @ObservationIgnored private let calendar = Calendar.wearDay
    @ObservationIgnored private var hasPrepared = false

    init(
        store: WardrobeStore,
        generateOutfit: GenerateOutfitUseCase,
        suggestReplacement: SuggestReplacementUseCase,
        cycleOutfitItem: CycleOutfitItemUseCase,
        selectOutfitItem: SelectOutfitItemUseCase,
        addOutfitSlot: AddOutfitSlotUseCase,
        saveOutfit: SaveOutfitUseCase,
        getForecast: GetForecastUseCase,
        now: Date = .now
    ) {
        self.store = store
        self.generateOutfit = generateOutfit
        self.suggestReplacement = suggestReplacement
        self.cycleOutfitItem = cycleOutfitItem
        self.selectOutfitItem = selectOutfitItem
        self.addOutfitSlot = addOutfitSlot
        self.saveOutfit = saveOutfit
        self.getForecast = getForecast
        date = Calendar.wearDay.startOfDay(for: now)
    }

    // MARK: Derived

    var weather: Weather { getForecast(for: date) }
    var context: StylingContext { StylingContext(date: date, weather: weather, occasion: occasion) }
    var isToday: Bool { calendar.isDateInToday(date) }

    var dayLabel: String {
        let weekday = date.formatted(.dateTime.weekday(.wide).locale(.wearDay))
        return isToday ? "Today · \(weekday)" : "\(weekday) · \(date.formatted(.dateTime.day().month(.abbreviated).locale(.wearDay)))"
    }

    var primarySlots: [OutfitSlot] { slots.filter(\.category.isPrimary) }
    var secondarySlots: [OutfitSlot] { slots.filter { !$0.category.isPrimary } }
    var addableCategories: [GarmentCategory] { addOutfitSlot.addableCategories(for: slots) }
    var isBusy: Bool { isGenerating || replacingSlotID != nil }
    var isEditingSavedOutfit: Bool { sourceOutfitID.flatMap(store.outfit(id:)) != nil }

    func item(for slot: OutfitSlot) -> ClothingItem? { store.item(id: slot.itemID) }

    func header(for slot: OutfitSlot) -> String {
        guard let item = item(for: slot) else { return slot.category.slotName.uppercased() }
        return OutfitRules.slotHeader(for: item, in: store.items)
    }

    func canCycle(_ slot: OutfitSlot) -> Bool { cycleOutfitItem.canCycle(slotID: slot.id, in: slots) }

    func direction(for slot: OutfitSlot) -> StepDirection { directions[slot.id] ?? .next }

    var suggestedName: String {
        sourceOutfitID.flatMap(store.outfit(id:))?.name
            ?? "\(occasion.displayName) look \(date.formatted(.dateTime.day().month(.abbreviated).locale(.wearDay)))"
    }

    /// The stylist needs at least a top and a bottom, or a dress.
    var canStyle: Bool {
        let categories = Set(store.items.map(\.category))
        return categories.contains(.dress) || categories.isSuperset(of: [.top, .bottom])
    }

    // MARK: Lifecycle

    /// Called when the screen appears. Loads today's plan or styles a new look.
    func prepare() async {
        pruneMissingItems()
        guard !hasPrepared, canStyle else { return }
        hasPrepared = true
        if let plan = store.plan(on: date), let outfit = store.outfit(id: plan.outfitID) {
            load(outfit)
            tip = Tip(text: "Planned for today: “\(outfit.name)”. Swap single items or let me reshuffle.", symbol: "calendar")
        } else {
            await regenerate()
        }
    }

    /// Handles requests from other features (outfits, calendar).
    func handle(_ request: AppRouter.StylistRequest) async {
        hasPrepared = true
        switch request {
        case .editOutfit(let id):
            guard let outfit = store.outfit(id: id) else { return }
            load(outfit)
            tip = Tip(text: "“\(outfit.name)” is loaded. You can save your changes again.", symbol: "pencil")
        case .styleDay(let day):
            date = calendar.startOfDay(for: day)
            await regenerate()
        }
    }

    // MARK: Actions

    func regenerate() async {
        guard !isGenerating, canStyle else { return }
        isGenerating = true
        defer { isGenerating = false }
        let suggestion = await generateOutfit(context: context)
        slots = reusingSlotIDs(suggestion.slots)
        for slot in slots { directions[slot.id] = .next }
        sourceOutfitID = nil
        tip = Tip(text: suggestion.reason)
    }

    func setOccasion(_ occasion: Occasion) async {
        guard occasion != self.occasion else { return }
        self.occasion = occasion
        await regenerate()
    }

    func resetToToday() async {
        date = calendar.startOfDay(for: .now)
        await regenerate()
    }

    func cycle(_ slot: OutfitSlot, _ direction: StepDirection) {
        let updated = cycleOutfitItem(slotID: slot.id, in: slots, direction: direction)
        guard updated != slots else { return }
        directions[slot.id] = direction
        slots = updated
    }

    func replaceWithAI(_ slot: OutfitSlot) async {
        guard !isBusy else { return }
        replacingSlotID = slot.id
        defer { replacingSlotID = nil }
        guard let result = await suggestReplacement(slotID: slot.id, in: slots, context: context) else {
            tip = Tip(text: "I couldn't find a matching alternative for this item in your wardrobe.", symbol: "exclamationmark.bubble")
            return
        }
        directions[slot.id] = .next
        slots = result.slots
        tip = Tip(text: result.reason)
    }

    func openPicker(for slot: OutfitSlot) {
        pickerRequest = PickerRequest(slotID: slot.id, category: slot.category)
    }

    /// Items and state for the "Pick from wardrobe" sheet.
    func pickerData(for request: PickerRequest) -> (items: [ClothingItem], current: UUID?, unavailable: Set<UUID>) {
        let current = slots.first { $0.id == request.slotID }?.itemID
        let unavailable = Set(slots.filter { $0.id != request.slotID }.map(\.itemID))
        return (store.items.filter { $0.category == request.category }, current, unavailable)
    }

    func select(_ item: ClothingItem, for slotID: UUID) {
        directions[slotID] = .next
        slots = selectOutfitItem(item, forSlot: slotID, in: slots)
    }

    func addSlot(_ category: GarmentCategory) {
        slots = addOutfitSlot(category, to: slots, context: context)
    }

    func removeSlot(_ slot: OutfitSlot) {
        slots.removeAll { $0.id == slot.id }
    }

    func save(name: String, planned: Bool, asNew: Bool) {
        let existing = asNew ? nil : sourceOutfitID.flatMap(store.outfit(id:))
        let outfit = Outfit(
            id: existing?.id ?? UUID(),
            name: name.trimmingCharacters(in: .whitespaces).isEmpty ? suggestedName : name,
            occasion: occasion,
            slots: slots,
            createdAt: existing?.createdAt ?? .now,
            isFavorite: existing?.isFavorite ?? false
        )
        saveOutfit(outfit, planOn: planned ? date : nil)
        sourceOutfitID = outfit.id
        tip = Tip(text: planned ? "“\(outfit.name)” is saved and added to your calendar." : "“\(outfit.name)” is saved to your outfits.", symbol: "heart.fill")
    }

    // MARK: Private

    private func load(_ outfit: Outfit) {
        slots = outfit.slots.filter { store.item(id: $0.itemID) != nil }
        occasion = outfit.occasion
        sourceOutfitID = outfit.id
    }

    /// Keeps slot identity per category, so cards animate instead of reappearing.
    private func reusingSlotIDs(_ newSlots: [OutfitSlot]) -> [OutfitSlot] {
        var available = slots
        return newSlots.map { slot in
            guard let index = available.firstIndex(where: { $0.category == slot.category }) else { return slot }
            var reused = slot
            reused.id = available.remove(at: index).id
            return reused
        }
    }

    private func pruneMissingItems() {
        let valid = slots.filter { store.item(id: $0.itemID) != nil }
        if valid.count != slots.count { slots = valid }
    }
}
