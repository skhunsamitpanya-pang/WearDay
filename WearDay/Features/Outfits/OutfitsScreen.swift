import SwiftUI

/// "Deine Outfits": saved looks as flat-lay cards.
struct OutfitsScreen: View {
    @State var viewModel: OutfitsViewModel
    @Namespace private var zoom

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ScreenHeader(eyebrow: "\(viewModel.totalCount) gespeichert", title: "Deine Outfits")
                    filters
                    grid
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .screenBackground()
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                OutfitDetailView(viewModel: viewModel, outfitID: id)
                    .navigationTransition(.zoom(sourceID: id, in: zoom))
            }
        }
    }

    private var filters: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                Chip(title: "Alle", isSelected: viewModel.selectedOccasion == nil && !viewModel.showFavoritesOnly) {
                    withAnimation(.snappy) {
                        viewModel.selectedOccasion = nil
                        viewModel.showFavoritesOnly = false
                    }
                }
                Chip(title: "Favoriten", symbol: "heart.fill", isSelected: viewModel.showFavoritesOnly) {
                    withAnimation(.snappy) { viewModel.showFavoritesOnly.toggle() }
                }
                ForEach(Occasion.allCases) { occasion in
                    Chip(title: occasion.displayName, symbol: occasion.symbol, isSelected: viewModel.selectedOccasion == occasion) {
                        withAnimation(.snappy) {
                            viewModel.selectedOccasion = viewModel.selectedOccasion == occasion ? nil : occasion
                        }
                    }
                }
            }
            .padding(.vertical, 2)
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }

    @ViewBuilder
    private var grid: some View {
        let outfits = viewModel.filteredOutfits
        if outfits.isEmpty {
            ContentUnavailableView(
                "Noch keine Outfits",
                systemImage: "rectangle.stack",
                description: Text("Stelle bei der Stylistin einen Look zusammen und tippe auf Speichern.")
            )
            .padding(.top, 40)
        } else {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(outfits) { outfit in
                    NavigationLink(value: outfit.id) {
                        OutfitCard(outfit: outfit, items: viewModel.items(of: outfit), subtitle: viewModel.nextPlanLabel(for: outfit))
                            .matchedTransitionSource(id: outfit.id, in: zoom)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(outfit.isFavorite ? "Kein Favorit mehr" : "Favorit", systemImage: outfit.isFavorite ? "heart.slash" : "heart") {
                            viewModel.toggleFavorite(outfit)
                        }
                        if viewModel.canEditInStylist {
                            Button("Bei der Stylistin bearbeiten", systemImage: "sparkle") { viewModel.editInStylist(outfit) }
                        }
                        Button("Löschen", systemImage: "trash", role: .destructive) {
                            withAnimation { viewModel.delete(outfit) }
                        }
                    }
                }
            }
            .animation(.snappy, value: outfits.map(\.id))
        }
    }
}

#Preview {
    let container = AppContainer.preview()
    OutfitsFeature.descriptor.makeView(container)
        .environment(\.photoStore, container.photos)
}
