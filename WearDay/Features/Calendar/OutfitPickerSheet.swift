import SwiftUI

/// Pick a saved outfit for a calendar day.
struct OutfitPickerSheet: View {
    let outfits: [Outfit]
    let itemsOf: (Outfit) -> [ClothingItem]
    var onSelect: (Outfit) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    ForEach(outfits) { outfit in
                        Button {
                            onSelect(outfit)
                            dismiss()
                        } label: {
                            OutfitCard(outfit: outfit, items: itemsOf(outfit))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .screenBackground()
            .navigationTitle("Outfit wählen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen", systemImage: "xmark") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
