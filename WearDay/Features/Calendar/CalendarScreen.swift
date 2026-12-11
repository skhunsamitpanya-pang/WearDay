import SwiftUI

/// "Dein Kalender": month grid with planned outfits and the selected day.
struct CalendarScreen: View {
    @State var viewModel: CalendarViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ScreenHeader(eyebrow: viewModel.monthTitle, title: "Dein Kalender") { monthControls }
                    monthGrid
                    selectedDay
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .screenBackground()
            .toolbarVisibility(.hidden, for: .navigationBar)
        }
        .sheet(isPresented: $viewModel.isOutfitPickerPresented) {
            OutfitPickerSheet(outfits: viewModel.savedOutfits, itemsOf: viewModel.items(of:)) { outfit in
                withAnimation(.snappy) { viewModel.assign(outfit) }
            }
        }
    }

    // MARK: Month

    private var monthControls: some View {
        GlassEffectContainer(spacing: 6) {
            HStack(spacing: 6) {
                glassIcon("chevron.left", label: "Vorheriger Monat") { viewModel.showMonth(offset: -1) }
                glassIcon("smallcircle.filled.circle", label: "Heute") { viewModel.showToday() }
                glassIcon("chevron.right", label: "Nächster Monat") { viewModel.showMonth(offset: 1) }
            }
        }
    }

    private func glassIcon(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.snappy) { action() }
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.foreground)
                .frame(width: 36, height: 36)
                .glassEffect(.regular.interactive(), in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private var monthGrid: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
        return VStack(spacing: 8) {
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(viewModel.weekdaySymbols, id: \.self) { symbol in
                    Text(symbol.uppercased())
                        .font(AppFont.sans(10, weight: .bold, relativeTo: .caption2))
                        .tracking(1)
                        .foregroundStyle(Theme.gold)
                }
            }
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(viewModel.days) { day in dayCell(day) }
            }
        }
        .padding(12)
        .cardStyle()
        .gesture(
            DragGesture(minimumDistance: 30).onEnded { value in
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                withAnimation(.snappy) { viewModel.showMonth(offset: value.translation.width < 0 ? 1 : -1) }
            }
        )
    }

    private func dayCell(_ day: CalendarViewModel.Day) -> some View {
        let isSelected = viewModel.isSelected(day.date)
        let isToday = viewModel.isToday(day.date)
        let colors = viewModel.planColors(on: day.date)
        return Button {
            withAnimation(.snappy) { viewModel.selectedDay = day.date }
        } label: {
            VStack(spacing: 4) {
                Text(viewModel.dayNumber(day.date))
                    .font(AppFont.sans(15, weight: isToday || isSelected ? .bold : .regular))
                    .foregroundStyle(isSelected ? .white : day.isInMonth ? Theme.foreground : Theme.muted.opacity(0.5))
                HStack(spacing: 2) {
                    ForEach(Array(colors.enumerated()), id: \.offset) { _, color in
                        Circle().fill(color.color).frame(width: 5, height: 5)
                            .overlay(Circle().strokeBorder(.white.opacity(0.6), lineWidth: 0.5))
                    }
                    if viewModel.isWorn(on: day.date) {
                        Image(systemName: "checkmark").font(.system(size: 6, weight: .heavy))
                            .foregroundStyle(isSelected ? .white : Theme.primary)
                    }
                }
                .frame(height: 6)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 7)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 12).fill(Theme.roseGradient)
                } else if isToday {
                    RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.primary, lineWidth: 1.2)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isSelected)
        .accessibilityLabel(day.date.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(.wearDay)) + (colors.isEmpty ? "" : ", Outfit geplant"))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: Selected day

    private var selectedDay: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(viewModel.selectedTitle)
                    .font(AppFont.serif(22, weight: .semibold, relativeTo: .title2))
                    .foregroundStyle(Theme.foreground)
                Spacer()
                WeatherBadge(weather: viewModel.selectedWeather)
                    .glassEffect(.regular, in: .capsule)
            }

            if let outfit = viewModel.selectedOutfit {
                plannedCard(outfit)
            } else {
                emptyDay
            }
        }
        .animation(.snappy, value: viewModel.selectedDay)
    }

    private func plannedCard(_ outfit: Outfit) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 14) {
                OutfitCollage(items: viewModel.selectedItems)
                    .padding(8)
                    .frame(width: 130)
                    .background(Theme.artworkBackdrop, in: .rect(cornerRadius: 16))
                VStack(alignment: .leading, spacing: 6) {
                    Eyebrow(viewModel.selectedPlan?.isWorn == true ? "Getragen ✓" : outfit.occasion.displayName)
                    Text(outfit.name)
                        .font(AppFont.serif(20, weight: .semibold, relativeTo: .title3))
                        .foregroundStyle(Theme.foreground)
                    Text(viewModel.selectedItems.map(\.name).joined(separator: " · "))
                        .font(AppFont.sans(12, relativeTo: .caption))
                        .foregroundStyle(Theme.muted)
                        .lineLimit(5)
                }
            }
            GlassEffectContainer(spacing: 8) {
                HStack(spacing: 8) {
                    if viewModel.canUseStylist {
                        toolButton("Bearbeiten", symbol: "sparkle") { viewModel.editSelectedOutfit() }
                    }
                    toolButton("Ändern", symbol: "arrow.left.arrow.right") { viewModel.isOutfitPickerPresented = true }
                    if viewModel.selectedPlan?.isWorn != true {
                        toolButton("Getragen", symbol: "checkmark") { withAnimation { viewModel.markSelectedWorn() } }
                    }
                    toolButton("Entfernen", symbol: "trash") { withAnimation { viewModel.clearSelected() } }
                }
            }
        }
        .padding(14)
        .cardStyle()
        .transition(.opacity.combined(with: .scale(scale: 0.97)))
    }

    /// Compact glass button: icon above a short label.
    private func toolButton(_ title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: symbol).font(.system(size: 16, weight: .semibold))
                Text(title)
                    .font(AppFont.sans(11, weight: .semibold, relativeTo: .caption))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(Theme.primaryDeep)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    private var emptyDay: some View {
        VStack(spacing: 14) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 30))
                .foregroundStyle(Theme.gold)
            Text(viewModel.isSelectedInPast ? "An diesem Tag ist nichts eingetragen." : "Noch kein Outfit geplant.")
                .font(AppFont.sans(14))
                .foregroundStyle(Theme.muted)
            if !viewModel.isSelectedInPast {
                GlassEffectContainer(spacing: 10) {
                    HStack(spacing: 10) {
                        Button {
                            viewModel.isOutfitPickerPresented = true
                        } label: {
                            Label("Outfit wählen", systemImage: "rectangle.stack").frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.glass)
                        .disabled(viewModel.savedOutfits.isEmpty)
                        if viewModel.canUseStylist {
                            Button {
                                viewModel.styleSelectedDay()
                            } label: {
                                Label("Neuer Look", systemImage: "sparkles").frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.glassProminent)
                        }
                    }
                    .font(AppFont.sans(14, weight: .semibold))
                    .controlSize(.large)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .cardStyle()
        .transition(.opacity)
    }
}

#Preview {
    let container = AppContainer.preview()
    CalendarFeature.descriptor.makeView(container)
        .environment(\.photoStore, container.photos)
}
