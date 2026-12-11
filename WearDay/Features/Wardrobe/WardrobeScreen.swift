import SwiftUI

/// "Your Wardrobe": searchable, filterable grid of every piece.
struct WardrobeScreen: View {
    @State var viewModel: WardrobeViewModel
    let makeDetail: (UUID) -> ItemDetailViewModel

    @Namespace private var zoom

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ScreenHeader(eyebrow: viewModel.totalCount == 1 ? "1 item" : "\(viewModel.totalCount) items", title: "Your Wardrobe") { menu }
                    if viewModel.totalCount == 0 {
                        emptyWardrobe
                    } else {
                        stats
                        SearchField(text: $viewModel.searchText, prompt: "Name, type or color")
                        filters
                        grid
                    }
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
        .confirmationDialog("Delete everything?", isPresented: $viewModel.isClearConfirmationPresented, titleVisibility: .visible) {
            Button("Delete everything", role: .destructive) { withAnimation { viewModel.clearAll() } }
        } message: {
            Text("All items, photos, outfits and calendar entries will be deleted. This can't be undone.")
        }
    }

    private var emptyWardrobe: some View {
        VStack(spacing: 18) {
            Image(systemName: "camera.viewfinder")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(Theme.primary)
                .frame(width: 96, height: 96)
                .background(Theme.secondary, in: .circle)
            VStack(spacing: 6) {
                Text("Your wardrobe is empty")
                    .font(AppFont.serif(26, weight: .semibold, relativeTo: .title2))
                    .foregroundStyle(Theme.foreground)
                Text("Scan your clothes with the camera or import photos. WearDay recognizes type and color on your iPhone.")
                    .font(AppFont.sans(15, relativeTo: .body))
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
            if let addItem = viewModel.addItem {
                Button(action: addItem) {
                    Label("Add your first item", systemImage: "plus")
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

    private var menu: some View {
        Menu {
            Picker("Sort", selection: $viewModel.sortOrder) {
                ForEach(WardrobeViewModel.SortOrder.allCases) { Text($0.title).tag($0) }
            }
            Toggle("Favorites only", systemImage: "heart", isOn: $viewModel.showFavoritesOnly)
            Divider()
            Button("Delete everything …", systemImage: "trash", role: .destructive) { viewModel.isClearConfirmationPresented = true }
                .disabled(viewModel.totalCount == 0)
        } label: {
            Image(systemName: "line.3.horizontal.decrease")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.foreground)
                .frame(width: 42, height: 42)
                .glassEffect(.regular.interactive(), in: .circle)
        }
        .accessibilityLabel("Sort and filter")
    }

    private var stats: some View {
        HStack(spacing: 10) {
            stat(value: viewModel.totalCount, label: "Items", symbol: "hanger")
            stat(value: viewModel.favoriteCount, label: "Favorites", symbol: "heart")
            stat(value: viewModel.neverWornCount, label: "Unworn", symbol: "tag")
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
                Chip(title: "All", isSelected: viewModel.selectedCategory == nil) {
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
            ContentUnavailableView("No matches", systemImage: "magnifyingglass", description: Text("Try a different filter."))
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
                        Button(item.isFavorite ? "Remove favorite" : "Favorite", systemImage: item.isFavorite ? "heart.slash" : "heart") {
                            viewModel.toggleFavorite(item)
                        }
                        Button("Delete", systemImage: "trash", role: .destructive) {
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
