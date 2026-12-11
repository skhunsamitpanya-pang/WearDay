import SwiftUI

@Observable
final class ItemDetailViewModel {
    let itemID: UUID
    var isDeleteConfirmationPresented = false

    @ObservationIgnored private let store: WardrobeStore
    @ObservationIgnored private let toggleFavoriteUseCase: ToggleItemFavoriteUseCase
    @ObservationIgnored private let deleteItemUseCase: DeleteClothingItemUseCase

    init(itemID: UUID, store: WardrobeStore, toggleFavorite: ToggleItemFavoriteUseCase, deleteItem: DeleteClothingItemUseCase) {
        self.itemID = itemID
        self.store = store
        self.toggleFavoriteUseCase = toggleFavorite
        self.deleteItemUseCase = deleteItem
    }

    var item: ClothingItem? { store.item(id: itemID) }
    var outfits: [Outfit] { store.outfits(containing: itemID) }
    func items(of outfit: Outfit) -> [ClothingItem] { store.items(of: outfit) }

    func toggleFavorite() { toggleFavoriteUseCase(itemID) }
    func delete() { deleteItemUseCase(itemID) }
}

struct ItemDetailView: View {
    @State var viewModel: ItemDetailViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            if let item = viewModel.item {
                VStack(alignment: .leading, spacing: 20) {
                    GarmentArtworkView(item: item)
                        .padding(40)
                        .frame(maxWidth: .infinity)
                        .frame(height: 320)
                        .background(Theme.artworkBackdrop, in: .rect(cornerRadius: Theme.cardRadius))
                        .cardStyle()

                    VStack(alignment: .leading, spacing: 4) {
                        Eyebrow("\(item.kind.displayName) · \(item.category.slotName)")
                        Text(item.name)
                            .font(AppFont.serif(30, relativeTo: .largeTitle))
                            .foregroundStyle(Theme.foreground)
                    }

                    facts(for: item)
                    tags(title: "Saisons", values: Season.allCases.filter(item.seasons.contains).map { ($0.displayName, $0.symbol) })
                    tags(title: "Anlässe", values: Occasion.allCases.filter(item.occasions.contains).map { ($0.displayName, $0.symbol) })
                    outfitsSection
                }
                .padding(16)
                .padding(.bottom, 24)
            }
        }
        .screenBackground()
        .toolbarVisibility(.visible, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button(viewModel.item?.isFavorite == true ? "Kein Favorit" : "Favorit",
                       systemImage: viewModel.item?.isFavorite == true ? "heart.fill" : "heart") {
                    viewModel.toggleFavorite()
                }
                .symbolEffect(.bounce, value: viewModel.item?.isFavorite)
                Button("Löschen", systemImage: "trash", role: .destructive) {
                    viewModel.isDeleteConfirmationPresented = true
                }
            }
        }
        .confirmationDialog("Teil löschen?", isPresented: $viewModel.isDeleteConfirmationPresented, titleVisibility: .visible) {
            Button("Löschen", role: .destructive) {
                viewModel.delete()
                dismiss()
            }
        } message: {
            Text("Das Teil wird auch aus allen gespeicherten Outfits entfernt.")
        }
    }

    private func facts(for item: ClothingItem) -> some View {
        HStack(spacing: 10) {
            fact(title: "Farbe", value: item.color.displayName) {
                Circle().fill(item.color.color).overlay(Circle().strokeBorder(Theme.border)).frame(width: 16, height: 16)
            }
            fact(title: "Getragen", value: "\(item.wearCount)×") {
                Image(systemName: "repeat").foregroundStyle(Theme.gold)
            }
            fact(title: "Zuletzt", value: item.lastWornAt?.formatted(.dateTime.day().month(.abbreviated).locale(.wearDay)) ?? "–") {
                Image(systemName: "clock").foregroundStyle(Theme.gold)
            }
        }
    }

    private func fact(title: String, value: String, @ViewBuilder icon: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            icon()
            Text(value)
                .font(AppFont.sans(15, weight: .semibold))
                .foregroundStyle(Theme.foreground)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(title)
                .font(AppFont.sans(11, relativeTo: .caption))
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .cardStyle(radius: 18, shadow: false)
        .accessibilityElement(children: .combine)
    }

    private func tags(title: String, values: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(title: title)
            FlowLayout {
                ForEach(values, id: \.0) { value in
                    Label(value.0, systemImage: value.1)
                        .font(AppFont.sans(13, weight: .medium, relativeTo: .subheadline))
                        .foregroundStyle(Theme.foreground)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Theme.secondary, in: .capsule)
                }
            }
        }
    }

    @ViewBuilder
    private var outfitsSection: some View {
        let outfits = viewModel.outfits
        if !outfits.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                SectionTitle(title: "In deinen Outfits", trailing: "\(outfits.count)")
                ScrollView(.horizontal) {
                    HStack(spacing: 12) {
                        ForEach(outfits) { outfit in
                            OutfitCard(outfit: outfit, items: viewModel.items(of: outfit))
                                .frame(width: 150)
                        }
                    }
                    .padding(.vertical, 2)
                }
                .scrollIndicators(.hidden)
                .scrollClipDisabled()
            }
        }
    }
}
