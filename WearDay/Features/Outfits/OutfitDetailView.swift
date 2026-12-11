import SwiftUI

struct OutfitDetailView: View {
    let viewModel: OutfitsViewModel
    let outfitID: UUID

    @Environment(\.dismiss) private var dismiss
    @State private var isPlanSheetPresented = false
    @State private var isDeleteConfirmationPresented = false
    @State private var planDate = Date.now
    @State private var wornFeedback = false

    var body: some View {
        ScrollView {
            if let outfit = viewModel.outfit(id: outfitID) {
                content(for: outfit)
            }
        }
        .screenBackground()
        .toolbarVisibility(.visible, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                if let outfit = viewModel.outfit(id: outfitID) {
                    Button(outfit.isFavorite ? "Not a favorite" : "Favorite", systemImage: outfit.isFavorite ? "heart.fill" : "heart") {
                        viewModel.toggleFavorite(outfit)
                    }
                    .symbolEffect(.bounce, value: outfit.isFavorite)
                }
                Button("Delete", systemImage: "trash", role: .destructive) { isDeleteConfirmationPresented = true }
            }
        }
        .confirmationDialog("Delete outfit?", isPresented: $isDeleteConfirmationPresented, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                if let outfit = viewModel.outfit(id: outfitID) { viewModel.delete(outfit) }
                dismiss()
            }
        } message: {
            Text("All calendar entries with this outfit will be removed too.")
        }
        .sheet(isPresented: $isPlanSheetPresented) { planSheet }
        .sensoryFeedback(.success, trigger: wornFeedback)
    }

    private func content(for outfit: Outfit) -> some View {
        let items = viewModel.items(of: outfit)
        return VStack(alignment: .leading, spacing: 20) {
            OutfitCollage(items: items)
                .padding(24)
                .frame(maxWidth: .infinity)
                .background(Theme.artworkBackdrop, in: .rect(cornerRadius: Theme.cardRadius))
                .cardStyle()

            VStack(alignment: .leading, spacing: 4) {
                Eyebrow("\(outfit.occasion.displayName) · \(items.count) items")
                Text(outfit.name)
                    .font(AppFont.serif(30, relativeTo: .largeTitle))
                    .foregroundStyle(Theme.foreground)
            }

            actions(for: outfit)

            VStack(alignment: .leading, spacing: 10) {
                SectionTitle(title: "Items")
                VStack(spacing: 0) {
                    ForEach(items) { item in
                        HStack(spacing: 12) {
                            GarmentArtworkView(item: item)
                                .padding(6)
                                .frame(width: 52, height: 52)
                                .background(Theme.artworkBackdrop, in: .rect(cornerRadius: 12))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name)
                                    .font(AppFont.sans(15, weight: .medium))
                                    .foregroundStyle(Theme.foreground)
                                Text("\(item.group.displayName) · \(item.color.displayName)")
                                    .font(AppFont.sans(12, relativeTo: .caption))
                                    .foregroundStyle(Theme.muted)
                            }
                            Spacer()
                        }
                        .padding(.vertical, 8)
                        .accessibilityElement(children: .combine)
                        if item.id != items.last?.id { Divider().overlay(Theme.border) }
                    }
                }
                .padding(.horizontal, 12)
                .cardStyle(radius: 18, shadow: false)
            }

            let plans = viewModel.plannedDays(for: outfit)
            if !plans.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    SectionTitle(title: "In your calendar", trailing: "\(plans.count)")
                    FlowLayout {
                        ForEach(plans) { plan in
                            Label(plan.day.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(.wearDay)),
                                  systemImage: plan.isWorn ? "checkmark.circle.fill" : "calendar")
                                .font(AppFont.sans(13, weight: .medium, relativeTo: .subheadline))
                                .foregroundStyle(Theme.foreground)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(Theme.secondary, in: .capsule)
                        }
                    }
                }
            }
        }
        .padding(16)
        .padding(.bottom, 24)
    }

    private func actions(for outfit: Outfit) -> some View {
        GlassEffectContainer(spacing: 10) {
            VStack(spacing: 10) {
                if viewModel.canEditInStylist {
                    Button {
                        viewModel.editInStylist(outfit)
                    } label: {
                        Label("Edit in Stylist", systemImage: "sparkle").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glassProminent)
                }
                HStack(spacing: 10) {
                    if viewModel.canPlan {
                        Button {
                            planDate = .now
                            isPlanSheetPresented = true
                        } label: {
                            Label("Plan", systemImage: "calendar.badge.plus").frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.glass)
                    }
                    Button {
                        viewModel.markWornToday(outfit)
                        wornFeedback.toggle()
                    } label: {
                        Label("Worn today", systemImage: "checkmark.circle").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glass)
                }
            }
            .font(AppFont.sans(15, weight: .semibold))
            .controlSize(.large)
        }
    }

    private var planSheet: some View {
        NavigationStack {
            DatePicker("Day", selection: $planDate, in: Calendar.wearDay.startOfDay(for: .now)..., displayedComponents: .date)
                .datePickerStyle(.graphical)
                .padding()
                .navigationTitle("Plan outfit")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel", systemImage: "xmark") { isPlanSheetPresented = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Plan", systemImage: "checkmark") {
                            if let outfit = viewModel.outfit(id: outfitID) { viewModel.plan(outfit, on: planDate) }
                            isPlanSheetPresented = false
                        }
                        .buttonStyle(.glassProminent)
                    }
                }
        }
        .presentationDetents([.medium, .large])
    }
}
