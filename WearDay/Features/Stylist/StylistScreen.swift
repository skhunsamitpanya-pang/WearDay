import SwiftUI

/// "Your Stylist": today's outfit board.
struct StylistScreen: View {
    @State var viewModel: StylistViewModel
    let router: AppRouter

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    header
                    if !viewModel.canStyle {
                        needsClothes
                    } else if let tip = viewModel.tip {
                        TipBanner(text: tip.text, symbol: tip.symbol) {
                            withAnimation(.snappy) { viewModel.tip = nil }
                        }
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .id(tip.id)
                    }
                    if viewModel.canStyle {
                        board
                        if !viewModel.slots.isEmpty { actions }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
                .animation(.snappy(duration: 0.35), value: viewModel.slots)
                .animation(.snappy, value: viewModel.tip)
                .animation(.easeInOut(duration: 0.2), value: viewModel.replacingSlotID)
            }
            .scrollIndicators(.hidden)
            .screenBackground()
            .toolbarVisibility(.hidden, for: .navigationBar)
            .overlay { if viewModel.isGenerating && viewModel.slots.isEmpty { ProgressView().tint(Theme.primary) } }
        }
        .task(id: viewModel.canStyle) { await viewModel.prepare() }
        .task(id: router.stylistRequest) {
            guard let request = router.stylistRequest else { return }
            router.stylistRequest = nil
            await viewModel.handle(request)
        }
        .sheet(item: $viewModel.pickerRequest) { request in
            let data = viewModel.pickerData(for: request)
            ItemPickerSheet(
                title: "Choose \(request.category.slotName.lowercased())",
                items: data.items,
                currentItemID: data.current,
                unavailableIDs: data.unavailable
            ) { item in
                viewModel.select(item, for: request.slotID)
            }
        }
        .sheet(isPresented: $viewModel.isSaveSheetPresented) {
            SaveOutfitSheet(
                suggestedName: viewModel.suggestedName,
                dayLabel: viewModel.dayLabel,
                isEditingSavedOutfit: viewModel.isEditingSavedOutfit,
                canPlan: router.isAvailable(.calendar)
            ) { name, planned, asNew in
                viewModel.save(name: name, planned: planned, asNew: asNew)
            }
        }
    }

    // MARK: Empty wardrobe

    private var needsClothes: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkles")
                .font(.system(size: 38, weight: .light))
                .foregroundStyle(Theme.gold)
                .frame(width: 88, height: 88)
                .background(Theme.secondary, in: .circle)
            VStack(spacing: 6) {
                Text("I need a few clothes first")
                    .font(AppFont.serif(24, weight: .semibold, relativeTo: .title2))
                    .foregroundStyle(Theme.foreground)
                    .multilineTextAlignment(.center)
                Text("Add at least a top and a bottom, or a dress. Then I'll put together looks for the weather and the occasion.")
                    .font(AppFont.sans(15, relativeTo: .body))
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
            if router.isAvailable(.addItem) {
                Button { router.openAddItem() } label: {
                    Label("Add clothes", systemImage: "camera.viewfinder")
                        .font(AppFont.sans(16, weight: .semibold))
                        .padding(.horizontal, 8)
                }
                .buttonStyle(.glassProminent)
                .controlSize(.large)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 32)
        .frame(maxWidth: .infinity)
        .cardStyle()
        .padding(.top, 8)
    }

    // MARK: Header

    private var header: some View {
        ScreenHeader(eyebrow: viewModel.dayLabel, title: "Your Stylist") {
            Menu {
                Picker("Occasion", selection: Binding(
                    get: { viewModel.occasion },
                    set: { occasion in Task { await viewModel.setOccasion(occasion) } }
                )) {
                    ForEach(Occasion.allCases) { occasion in
                        Label(occasion.displayName, systemImage: occasion.symbol).tag(occasion)
                    }
                }
                if !viewModel.isToday {
                    Divider()
                    Button("Style for today", systemImage: "arrow.uturn.backward") {
                        Task { await viewModel.resetToToday() }
                    }
                }
            } label: {
                WeatherBadge(weather: viewModel.weather, occasion: viewModel.occasion)
                    .glassEffect(.regular.interactive(), in: .capsule)
            }
            .accessibilityLabel("Weather and occasion, \(viewModel.weather.temperature) degrees, \(viewModel.occasion.displayName)")
        }
    }

    // MARK: Board

    private var board: some View {
        VStack(spacing: 12) {
            ForEach(viewModel.primarySlots) { slot in
                card(for: slot, compact: false)
            }
            if !viewModel.secondarySlots.isEmpty {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    ForEach(viewModel.secondarySlots) { slot in
                        card(for: slot, compact: true)
                    }
                }
            }
        }
        .opacity(viewModel.isGenerating ? 0.55 : 1)
        .blur(radius: viewModel.isGenerating ? 2 : 0)
    }

    private func card(for slot: OutfitSlot, compact: Bool) -> some View {
        OutfitSlotCard(
            item: viewModel.item(for: slot),
            header: viewModel.header(for: slot),
            direction: viewModel.direction(for: slot),
            canCycle: viewModel.canCycle(slot),
            isReplacing: viewModel.replacingSlotID == slot.id,
            isCompact: compact,
            onCycle: { direction in withAnimation(.snappy(duration: 0.32)) { viewModel.cycle(slot, direction) } },
            onReplaceWithAI: { Task { await viewModel.replaceWithAI(slot) } },
            onPick: { viewModel.openPicker(for: slot) },
            onRemove: { withAnimation(.snappy) { viewModel.removeSlot(slot) } }
        )
        .transition(.scale(scale: 0.92).combined(with: .opacity))
    }

    // MARK: Actions

    private var actions: some View {
        VStack(spacing: 12) {
            if !viewModel.addableCategories.isEmpty {
                Menu {
                    ForEach(viewModel.addableCategories) { category in
                        Button(category.slotName, systemImage: category.symbol) {
                            withAnimation(.snappy) { viewModel.addSlot(category) }
                        }
                    }
                } label: {
                    Label("Add item", systemImage: "plus")
                        .font(AppFont.sans(13, weight: .semibold, relativeTo: .subheadline))
                        .foregroundStyle(Theme.primaryDeep)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background {
                            RoundedRectangle(cornerRadius: 18)
                                .strokeBorder(Theme.primary.opacity(0.45), style: StrokeStyle(lineWidth: 1.2, dash: [5, 4]))
                        }
                }
            }

            GlassEffectContainer(spacing: 12) {
                HStack(spacing: 12) {
                    Button {
                        Task { await viewModel.regenerate() }
                    } label: {
                        Label("Reshuffle", systemImage: "wand.and.sparkles")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glass)

                    Button {
                        viewModel.isSaveSheetPresented = true
                    } label: {
                        Label("Save", systemImage: "heart")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glassProminent)
                    .disabled(viewModel.slots.isEmpty)
                }
                .font(AppFont.sans(15, weight: .semibold))
                .controlSize(.large)
            }
            .disabled(viewModel.isBusy)
        }
        .padding(.top, 4)
    }
}

#Preview {
    let container = AppContainer.preview()
    StylistFeature.descriptor.makeView(container)
        .environment(\.photoStore, container.photos)
}
