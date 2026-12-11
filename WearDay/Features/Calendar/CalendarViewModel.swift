import Foundation
import Observation

@Observable
final class CalendarViewModel {
    struct Day: Identifiable, Hashable {
        let date: Date
        let isInMonth: Bool
        var id: Date { date }
    }

    private(set) var month: Date
    var selectedDay: Date
    var isOutfitPickerPresented = false

    @ObservationIgnored private let store: WardrobeStore
    @ObservationIgnored private let planOutfitUseCase: PlanOutfitUseCase
    @ObservationIgnored private let markWornUseCase: MarkOutfitWornUseCase
    @ObservationIgnored private let getForecast: GetForecastUseCase
    @ObservationIgnored private let router: AppRouter
    @ObservationIgnored private let calendar = Calendar.wearDay

    init(store: WardrobeStore, planOutfit: PlanOutfitUseCase, markWorn: MarkOutfitWornUseCase, getForecast: GetForecastUseCase, router: AppRouter, now: Date = .now) {
        self.store = store
        planOutfitUseCase = planOutfit
        markWornUseCase = markWorn
        self.getForecast = getForecast
        self.router = router
        let today = Calendar.wearDay.startOfDay(for: now)
        selectedDay = today
        month = Calendar.wearDay.dateInterval(of: .month, for: today)?.start ?? today
    }

    // MARK: Month grid

    var monthTitle: String { month.formatted(.dateTime.month(.wide).year().locale(.wearDay)) }

    var weekdaySymbols: [String] {
        let symbols = calendar.shortStandaloneWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }

    /// Full weeks covering the displayed month, Monday first.
    var days: [Day] {
        guard let interval = calendar.dateInterval(of: .month, for: month),
              let firstWeek = calendar.dateInterval(of: .weekOfYear, for: interval.start),
              let lastDay = calendar.date(byAdding: .day, value: -1, to: interval.end),
              let lastWeek = calendar.dateInterval(of: .weekOfYear, for: lastDay) else { return [] }
        var days: [Day] = []
        var date = firstWeek.start
        while date < lastWeek.end {
            days.append(Day(date: date, isInMonth: calendar.isDate(date, equalTo: month, toGranularity: .month)))
            date = calendar.date(byAdding: .day, value: 1, to: date) ?? lastWeek.end
        }
        return days
    }

    func showMonth(offset: Int) {
        if let next = calendar.date(byAdding: .month, value: offset, to: month) { month = next }
    }

    func showToday() {
        let today = calendar.startOfDay(for: .now)
        selectedDay = today
        month = calendar.dateInterval(of: .month, for: today)?.start ?? today
    }

    func isToday(_ date: Date) -> Bool { calendar.isDateInToday(date) }
    func isSelected(_ date: Date) -> Bool { calendar.isDate(date, inSameDayAs: selectedDay) }
    func dayNumber(_ date: Date) -> String { "\(calendar.component(.day, from: date))" }

    /// Colors of the planned outfit's main pieces, for the dots in the grid.
    func planColors(on date: Date) -> [GarmentColor] {
        guard let plan = store.plan(on: date), let outfit = store.outfit(id: plan.outfitID) else { return [] }
        return store.items(of: outfit).filter(\.category.isPrimary).prefix(3).map(\.color)
    }

    func isWorn(on date: Date) -> Bool { store.plan(on: date)?.isWorn ?? false }

    // MARK: Selected day

    var selectedTitle: String {
        selectedDay.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(.wearDay))
    }

    var selectedWeather: Weather { getForecast(for: selectedDay) }
    var selectedPlan: PlannedOutfit? { store.plan(on: selectedDay) }
    var selectedOutfit: Outfit? { selectedPlan.flatMap { store.outfit(id: $0.outfitID) } }
    var selectedItems: [ClothingItem] { selectedOutfit.map(store.items(of:)) ?? [] }
    var isSelectedInPast: Bool { selectedDay < calendar.startOfDay(for: .now) }

    var savedOutfits: [Outfit] { store.outfits.sorted { $0.createdAt > $1.createdAt } }
    func items(of outfit: Outfit) -> [ClothingItem] { store.items(of: outfit) }

    var canUseStylist: Bool { router.isAvailable(.stylist) }

    func assign(_ outfit: Outfit) { planOutfitUseCase(outfit.id, on: selectedDay) }
    func clearSelected() { planOutfitUseCase.clear(on: selectedDay) }

    func markSelectedWorn() {
        guard let outfit = selectedOutfit else { return }
        markWornUseCase(outfit.id, on: selectedDay)
    }

    func styleSelectedDay() { router.openStylist(.styleDay(selectedDay)) }

    func editSelectedOutfit() {
        guard let outfit = selectedOutfit else { return }
        router.openStylist(.editOutfit(outfit.id))
    }
}
