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
                        Toggle("Im Kalender eintragen (\(dayLabel))", isOn: $planned)
                    }
                    if isEditingSavedOutfit {
                        Toggle("Als neues Outfit speichern", isOn: $asNew)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle(isEditingSavedOutfit && !asNew ? "Outfit aktualisieren" : "Outfit speichern")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern", systemImage: "checkmark") {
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
