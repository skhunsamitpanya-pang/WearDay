import SwiftUI

/// "Pick from wardrobe": the wardrobe filtered to one category, grouped by
/// kind. Items worn in other slots are shown but disabled.
struct ItemPickerSheet: View {
    let title: String
    let items: [ClothingItem]
    let currentItemID: UUID?
    let unavailableIDs: Set<UUID>
    var onSelect: (ClothingItem) -> Void

    @Environment(\.dismiss) private var dismiss

    private var sections: [(name: String, items: [ClothingItem])] {
        Dictionary(grouping: items, by: \.group.displayName)
            .map { (name: $0.key, items: $0.value.sorted { $0.name < $1.name }) }
            .sorted { $0.name < $1.name }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 20) {
                    ForEach(sections, id: \.name) { section in
                        VStack(alignment: .leading, spacing: 10) {
                            Eyebrow("\(section.name) · \(section.items.count)")
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 10)], spacing: 10) {
                                ForEach(section.items) { item in tile(for: item) }
                            }
                        }
                    }
                }
                .padding(16)
            }
            .screenBackground()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .overlay {
                if items.isEmpty {
                    ContentUnavailableView("Nothing in your wardrobe", systemImage: "hanger", description: Text("Add an item of this category first."))
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func tile(for item: ClothingItem) -> some View {
        let isCurrent = item.id == currentItemID
        let isUnavailable = unavailableIDs.contains(item.id)
        return Button {
            onSelect(item)
            dismiss()
        } label: {
            ItemTile(item: item, badge: isCurrent ? "Current" : isUnavailable ? "In outfit" : nil, isDimmed: isUnavailable)
                .overlay {
                    if isCurrent {
                        RoundedRectangle(cornerRadius: 22).strokeBorder(Theme.primary, lineWidth: 2)
                    }
                }
        }
        .buttonStyle(.plain)
        .disabled(isUnavailable || isCurrent)
    }
}
