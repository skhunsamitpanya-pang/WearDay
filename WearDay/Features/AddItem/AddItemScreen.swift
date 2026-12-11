import SwiftUI
import PhotosUI

/// "+" sheet: add a new piece with live preview and optional photo.
struct AddItemScreen: View {
    @State var viewModel: AddItemViewModel
    @State private var photoSelection: PhotosPickerItem?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    preview
                    photoRow
                    if let message = viewModel.detectionMessage {
                        TipBanner(text: message, symbol: "camera.viewfinder")
                    }
                    nameField
                    section("Kategorie") {
                        options(GarmentCategory.allCases, selected: { $0 == viewModel.category }, title: \.slotName) { category in
                            viewModel.category = category
                        }
                    }
                    section("Art") {
                        options(viewModel.kindOptions, selected: { $0 == viewModel.kind }, title: \.displayName) { kind in
                            viewModel.kind = kind
                        }
                    }
                    section("Farbe · \(viewModel.color.displayName)") { colorGrid }
                    section("Saison") {
                        options(Season.allCases, selected: viewModel.seasons.contains, title: \.displayName) { viewModel.toggle($0) }
                    }
                    section("Anlass") {
                        options(Occasion.allCases, selected: viewModel.occasions.contains, title: \.displayName) { viewModel.toggle($0) }
                    }
                }
                .padding(16)
                .padding(.bottom, 24)
                .animation(.snappy, value: viewModel.category)
                .animation(.snappy, value: viewModel.detectionMessage)
            }
            .scrollDismissesKeyboard(.immediately)
            .screenBackground()
            .navigationTitle("Neues Teil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern", systemImage: "checkmark") {
                        viewModel.save()
                        dismiss()
                    }
                    .buttonStyle(.glassProminent)
                    .disabled(!viewModel.canSave)
                }
            }
        }
        .onChange(of: photoSelection) { _, selection in
            guard let selection else { return }
            Task {
                if let data = try? await selection.loadTransferable(type: Data.self) {
                    await viewModel.usePhoto(data)
                }
                photoSelection = nil
            }
        }
    }

    // MARK: Parts

    private var preview: some View {
        ZStack {
            if let data = viewModel.photoData, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .clipShape(.rect(cornerRadius: 16))
            } else {
                GarmentIllustration(kind: viewModel.kind, color: viewModel.color)
                    .id("\(viewModel.kind)-\(viewModel.color)")
                    .transition(.scale(scale: 0.85).combined(with: .opacity))
            }
            if viewModel.isAnalyzing {
                RoundedRectangle(cornerRadius: 16).fill(.ultraThinMaterial)
                VStack(spacing: 8) {
                    Image(systemName: "sparkles")
                        .font(.title)
                        .foregroundStyle(Theme.gold)
                        .symbolEffect(.variableColor.iterative, options: .repeating)
                    Text("KI analysiert …")
                        .font(AppFont.sans(13, weight: .medium))
                        .foregroundStyle(Theme.muted)
                }
            }
        }
        .padding(.horizontal, 30)
        .padding(.top, 24)
        .padding(.bottom, 66)
        .frame(maxWidth: .infinity)
        .frame(height: 260)
        .background(Theme.artworkBackdrop, in: .rect(cornerRadius: Theme.cardRadius))
        .cardStyle()
        .overlay(alignment: .bottomLeading) {
            VStack(alignment: .leading, spacing: 2) {
                Eyebrow(viewModel.draft.group.displayName)
                Text(viewModel.displayName)
                    .font(AppFont.serif(18, weight: .semibold, relativeTo: .headline))
                    .foregroundStyle(Theme.foreground)
            }
            .padding(14)
        }
        .animation(.snappy, value: viewModel.kind)
        .animation(.snappy, value: viewModel.color)
    }

    private var photoRow: some View {
        HStack(spacing: 10) {
            PhotosPicker(selection: $photoSelection, matching: .images, photoLibrary: .shared()) {
                Label(viewModel.photoData == nil ? "Foto wählen" : "Anderes Foto", systemImage: "photo.on.rectangle.angled")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glass)
            if viewModel.photoData != nil {
                Button("Foto entfernen", systemImage: "trash") { viewModel.removePhoto() }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.glass)
            }
        }
        .font(AppFont.sans(14, weight: .semibold))
        .controlSize(.large)
        .disabled(viewModel.isAnalyzing)
    }

    private var nameField: some View {
        section("Name") {
            TextField(viewModel.displayName, text: $viewModel.name)
                .font(AppFont.sans(16))
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Theme.card, in: .rect(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Theme.border))
                .submitLabel(.done)
        }
    }

    private var colorGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 38), spacing: 10)], spacing: 10) {
            ForEach(GarmentColor.allCases) { color in
                let isSelected = viewModel.color == color
                Button {
                    viewModel.color = color
                } label: {
                    Circle()
                        .fill(LinearGradient(colors: [color.highlight, color.color], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .overlay(Circle().strokeBorder(Theme.border))
                        .padding(3)
                        .overlay(Circle().strokeBorder(isSelected ? Theme.primary : .clear, lineWidth: 2))
                        .frame(width: 38, height: 38)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(color.displayName)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: viewModel.color)
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Eyebrow(title)
            content()
        }
    }

    private func options<T: Hashable>(_ values: [T], selected: @escaping (T) -> Bool, title: KeyPath<T, String>, action: @escaping (T) -> Void) -> some View {
        FlowLayout {
            ForEach(values, id: \.self) { value in
                Chip(title: value[keyPath: title], isSelected: selected(value)) { action(value) }
            }
        }
    }
}

#Preview {
    AddItemFeature.descriptor.makeView(.preview())
}
