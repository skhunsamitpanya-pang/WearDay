import SwiftUI

/// "Dein Schrank": searchable, filterable grid of every piece.
struct WardrobeScreen: View {
    @State var viewModel: WardrobeViewModel
    let makeDetail: (UUID) -> ItemDetailViewModel

    @Namespace private var zoom

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ScreenHeader(eyebrow: "\(viewModel.totalCount) Teile", title: "Dein Schrank") { menu }
                    stats
                    SearchField(text: $viewModel.searchText, prompt: "Name, Art oder Farbe")
                    filters
                    grid
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.immediately)
            .screenBackground()
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                ItemDetailView(viewModel: makeDetail(id))
                    .navigationTransition(.zoom(sourceID: id, in: zoom))
            }
        }
        .confirmationDialog("Demo-Daten", isPresented: $viewModel.isResetConfirmationPresented, titleVisibility: .visible) {
            Button("Demo-Daten neu erzeugen", role: .destructive) { withAnimation { viewModel.resetToDemoData() } }
            Button("Alles löschen", role: .destructive) { withAnimation { viewModel.clearAll() } }
        } message: {
            Text("Dein Schrank, alle Outfits und Kalendereinträge werden ersetzt.")
        }
    }

    private var menu: some View {
        Menu {
            Picker("Sortieren", selection: $viewModel.sortOrder) {
                ForEach(WardrobeViewModel.SortOrder.allCases) { Text($0.title).tag($0) }
            }
            Toggle("Nur Favoriten", systemImage: "heart", isOn: $viewModel.showFavoritesOnly)
            Divider()
            Button("Demo-Daten …", systemImage: "arrow.counterclockwise") { viewModel.isResetConfirmationPresented = true }
        } label: {
            Image(systemName: "line.3.horizontal.decrease")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.foreground)
                .frame(width: 42, height: 42)
                .glassEffect(.regular.interactive(), in: .circle)
        }
        .accessibilityLabel("Sortieren und filtern")
    }

    private var stats: some View {
        HStack(spacing: 10) {
            stat(value: viewModel.totalCount, label: "Teile", symbol: "hanger")
            stat(value: viewModel.favoriteCount, label: "Favoriten", symbol: "heart")
            stat(value: viewModel.neverWornCount, label: "Ungetragen", symbol: "tag")
        }
    }

    private func stat(value: Int, label: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: symbol).font(.caption).foregroundStyle(Theme.gold)
            Text("\(value)")
                .font(AppFont.serif(24, relativeTo: .title2))
                .foregroundStyle(Theme.foreground)
                .contentTransition(.numericText())
            Text(label)
                .font(AppFont.sans(11, relativeTo: .caption))
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .cardStyle(radius: 18, shadow: false)
        .accessibilityElement(children: .combine)
    }

    private var filters: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                Chip(title: "Alle", isSelected: viewModel.selectedCategory == nil) {
                    withAnimation(.snappy) { viewModel.selectedCategory = nil }
                }
                ForEach(viewModel.categories) { category in
                    Chip(title: category.pluralName, isSelected: viewModel.selectedCategory == category) {
                        withAnimation(.snappy) { viewModel.selectedCategory = category }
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
        let items = viewModel.filteredItems
        if items.isEmpty {
            ContentUnavailableView(
                viewModel.totalCount == 0 ? "Dein Schrank ist leer" : "Keine Treffer",
                systemImage: viewModel.totalCount == 0 ? "hanger" : "magnifyingglass",
                description: Text(viewModel.totalCount == 0 ? "Tippe auf + um dein erstes Teil hinzuzufügen." : "Versuche einen anderen Filter.")
            )
            .padding(.top, 40)
        } else {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 12)], spacing: 12) {
                ForEach(items) { item in
                    NavigationLink(value: item.id) {
                        ItemTile(item: item)
                            .matchedTransitionSource(id: item.id, in: zoom)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(item.isFavorite ? "Kein Favorit mehr" : "Favorit", systemImage: item.isFavorite ? "heart.slash" : "heart") {
                            viewModel.toggleFavorite(item)
                        }
                        Button("Löschen", systemImage: "trash", role: .destructive) {
                            withAnimation { viewModel.delete(item) }
                        }
                    }
                }
            }
            .animation(.snappy, value: items.map(\.id))
        }
    }
}

#Preview {
    let container = AppContainer.preview()
    WardrobeFeature.descriptor.makeView(container)
        .environment(\.photoStore, container.photos)
}
