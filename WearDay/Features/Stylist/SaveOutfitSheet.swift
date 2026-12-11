import SwiftUI

struct SaveOutfitSheet: View {
    let suggestedName: String
    let dayLabel: String
    let isEditingSavedOutfit: Bool
    let canPlan: Bool
    var onSave: (_ name: String, _ planned: Bool, _ asNew: Bool) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var planned = true
    @State private var asNew = false
    @FocusState private var isNameFocused: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField(suggestedName, text: $name)
                        .focused($isNameFocused)
                        .submitLabel(.done)
                }
                Section {
                    if canPlan {
                        Toggle("Add to calendar (\(dayLabel))", isOn: $planned)
                    }
                    if isEditingSavedOutfit {
                        Toggle("Save as new outfit", isOn: $asNew)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle(isEditingSavedOutfit && !asNew ? "Update outfit" : "Save outfit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark") {
                        onSave(name, canPlan && planned, asNew)
                        dismiss()
                    }
                    .buttonStyle(.glassProminent)
                }
            }
        }
        .presentationDetents([.medium])
        .onAppear {
            name = isEditingSavedOutfit ? suggestedName : ""
            planned = canPlan
        }
    }
}
