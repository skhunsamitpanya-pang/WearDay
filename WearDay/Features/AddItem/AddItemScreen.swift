import SwiftUI
import PhotosUI

/// "+" sheet: scan a garment with the camera or from photos (recognized on-device),
/// bulk-import several photos, or add an item by hand.
struct AddItemScreen: View {
    @State var viewModel: AddItemViewModel
    @State private var photoSelection: PhotosPickerItem?
    @State private var bulkSelection: [PhotosPickerItem] = []
    @State private var isCameraPresented = false
    @State private var scanImage: UIImage?
    @State private var photoImage: UIImage?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    if viewModel.isImporting {
                        importProgress
                    } else if viewModel.isEditing {
                        form
                    } else {
                        start
                    }
                }
                .padding(16)
                .padding(.bottom, 24)
                .animation(.snappy, value: viewModel.category)
                .animation(.snappy, value: viewModel.detectionMessage)
                .animation(.snappy, value: viewModel.isEditing)
            }
            .scrollDismissesKeyboard(.immediately)
            .screenBackground()
            .navigationTitle(viewModel.isImporting ? "Import photos" : "New item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
        }
        .onChange(of: photoSelection) { _, selection in
            guard let selection else { return }
            Task {
                if let data = try? await selection.loadTransferable(type: Data.self) { await scan(data) }
                photoSelection = nil
            }
        }
        .onChange(of: bulkSelection) { _, selection in
            guard !selection.isEmpty else { return }
            Task {
                var photos: [Data] = []
                for item in selection {
                    if let data = try? await item.loadTransferable(type: Data.self) { photos.append(data) }
                }
                bulkSelection = []
                await viewModel.importPhotos(photos)
            }
        }
        .onChange(of: viewModel.photoData) { _, data in photoImage = data.flatMap(UIImage.init(data:)) }
        .fullScreenCover(isPresented: $isCameraPresented) {
            CameraPicker { data in Task { await scan(data) } }
                .ignoresSafeArea()
        }
        .interactiveDismissDisabled(viewModel.isImporting && !viewModel.isImportFinished)
    }

    private func scan(_ data: Data) async {
        scanImage = UIImage(data: data)?.preparingThumbnail(of: CGSize(width: 1200, height: 1200))
        await viewModel.scan(data)
        scanImage = nil
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        if viewModel.isImportFinished {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done", systemImage: "checkmark") { dismiss() }
                    .buttonStyle(.glassProminent)
            }
        } else if !viewModel.isImporting {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", systemImage: "xmark") { dismiss() }
            }
            if viewModel.isEditing {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark") {
                        viewModel.save()
                        dismiss()
                    }
                    .buttonStyle(.glassProminent)
                    .disabled(!viewModel.canSave)
                }
            }
        }
    }

    // MARK: Start

    private var start: some View {
        VStack(spacing: 22) {
            VStack(spacing: 14) {
                Image(systemName: "camera.viewfinder")
                    .font(.system(size: 46, weight: .light))
                    .foregroundStyle(.white)
                    .frame(width: 104, height: 104)
                    .background(Theme.roseGradient, in: .circle)
                    .shadow(color: Theme.shadow, radius: 16, y: 8)
                Text("Scan your clothes")
                    .font(AppFont.serif(28, weight: .semibold, relativeTo: .title))
                    .foregroundStyle(Theme.foreground)
                Text("WearDay removes the background and recognizes type and color, right on your iPhone. Works best with one item, laid flat or on a hanger, in front of a plain background.")
                    .font(AppFont.sans(15, relativeTo: .body))
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 12)

            VStack(spacing: 10) {
                if CameraPicker.isAvailable {
                    Button { isCameraPresented = true } label: {
                        Label("Scan with camera", systemImage: "camera.fill").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glassProminent)
                }
                PhotosPicker(selection: $photoSelection, matching: .images, photoLibrary: .shared()) {
                    Label("Choose a photo", systemImage: "photo").frame(maxWidth: .infinity)
                }
                .buttonStyle(.glass)
                PhotosPicker(selection: $bulkSelection, maxSelectionCount: 30, selectionBehavior: .ordered, matching: .images, photoLibrary: .shared()) {
                    Label("Import several photos", systemImage: "photo.stack").frame(maxWidth: .infinity)
                }
                .buttonStyle(.glass)
            }
            .font(AppFont.sans(16, weight: .semibold))
            .controlSize(.large)

            Button("Add without a photo") { withAnimation(.snappy) { viewModel.startManually() } }
                .font(AppFont.sans(14, weight: .semibold))
                .foregroundStyle(Theme.primaryDeep)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Bulk import

    private var importProgress: some View {
        let done = viewModel.importedItems.count + viewModel.importFailures
        return VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Eyebrow(viewModel.isImportFinished ? "Done" : "Scanning \(min(done + 1, viewModel.importTotal)) of \(viewModel.importTotal)")
                Text(viewModel.isImportFinished
                     ? (viewModel.importedItems.count == 1 ? "1 item added" : "\(viewModel.importedItems.count) items added")
                     : "Recognizing your clothes …")
                    .font(AppFont.serif(26, weight: .semibold, relativeTo: .title2))
                    .foregroundStyle(Theme.foreground)
                    .contentTransition(.numericText())
                ProgressView(value: Double(done), total: Double(max(viewModel.importTotal, 1)))
                    .tint(Theme.primary)
            }
            if viewModel.isImportFinished {
                TipBanner(
                    text: viewModel.importFailures > 0
                        ? "\(viewModel.importFailures) photo(s) couldn't be read. Tap an item in your wardrobe to fix its type or color."
                        : "Tap an item in your wardrobe to fix its type or color.",
                    symbol: "info.circle"
                )
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 12)], spacing: 12) {
                ForEach(viewModel.importedItems) { item in
                    ItemTile(item: item)
                        .transition(.scale(scale: 0.8).combined(with: .opacity))
                }
            }
            .animation(.snappy, value: viewModel.importedItems.map(\.id))
        }
    }

    // MARK: Review form

    @ViewBuilder
    private var form: some View {
        preview
        if !viewModel.isAnalyzing { photoRow }
        if let message = viewModel.detectionMessage {
            TipBanner(text: message, symbol: "camera.viewfinder")
        }
        if !viewModel.isAnalyzing {
            nameField
            section("Category") {
                options(GarmentCategory.allCases, selected: { $0 == viewModel.category }, title: \.slotName) { category in
                    viewModel.category = category
                }
            }
            section("Type") {
                options(viewModel.kindOptions, selected: { $0 == viewModel.kind }, title: \.displayName) { kind in
                    viewModel.kind = kind
                }
            }
            section("Color · \(viewModel.color.displayName)") { colorGrid }
            section("Season") {
                options(Season.allCases, selected: viewModel.seasons.contains, title: \.displayName) { viewModel.toggle($0) }
            }
            section("Occasion") {
                options(Occasion.allCases, selected: viewModel.occasions.contains, title: \.displayName) { viewModel.toggle($0) }
            }
        }
    }

    private var preview: some View {
        ZStack {
            if viewModel.isAnalyzing {
                if let scanImage {
                    Image(uiImage: scanImage)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                }
                ScanningOverlay()
            } else {
                Group {
                    if let photoImage {
                        Image(uiImage: photoImage)
                            .resizable()
                            .scaledToFit()
                            .clipShape(.rect(cornerRadius: viewModel.recognition?.isCutout == true ? 0 : 16))
                            .shadow(color: .black.opacity(0.12), radius: 8, y: 6)
                    } else {
                        GarmentIllustration(kind: viewModel.kind, color: viewModel.color)
                            .id("\(viewModel.kind)-\(viewModel.color)")
                            .transition(.scale(scale: 0.85).combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 30)
                .padding(.top, 24)
                .padding(.bottom, 66)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay(alignment: .bottomLeading) {
                    VStack(alignment: .leading, spacing: 2) {
                        Eyebrow(viewModel.draft.group.displayName)
                        Text(viewModel.displayName)
                            .font(AppFont.serif(18, weight: .semibold, relativeTo: .headline))
                            .foregroundStyle(Theme.foreground)
                    }
                    .padding(14)
                }
                .overlay(alignment: .topTrailing) {
                    if let recognition = viewModel.recognition {
                        Label("\(Int((recognition.confidence * 100).rounded())) % sure", systemImage: "sparkles")
                            .font(AppFont.sans(12, weight: .semibold))
                            .foregroundStyle(Theme.primaryDeep)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .glassEffect(.regular, in: .capsule)
                            .padding(12)
                    }
                }
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 300)
        .background(Theme.artworkBackdrop)
        .clipShape(.rect(cornerRadius: Theme.cardRadius))
        .cardStyle()
        .animation(.snappy, value: viewModel.kind)
        .animation(.snappy, value: viewModel.color)
        .animation(.easeInOut(duration: 0.35), value: viewModel.isAnalyzing)
    }

    private var photoRow: some View {
        HStack(spacing: 10) {
            if CameraPicker.isAvailable {
                Button("Scan again", systemImage: "camera") { isCameraPresented = true }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.glass)
            }
            PhotosPicker(selection: $photoSelection, matching: .images, photoLibrary: .shared()) {
                Label(viewModel.photoData == nil ? "Add a photo" : "Other photo", systemImage: "photo.on.rectangle.angled")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glass)
            if viewModel.photoData != nil {
                Button("Remove photo", systemImage: "trash") { viewModel.removePhoto() }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.glass)
            }
        }
        .font(AppFont.sans(14, weight: .semibold))
        .controlSize(.large)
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
