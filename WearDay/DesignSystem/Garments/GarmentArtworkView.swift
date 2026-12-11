import SwiftUI

extension EnvironmentValues {
    /// Where garment photos come from. Set once by the app shell.
    @Entry var photoStore: (any PhotoStoring)? = nil
}

extension GarmentColor {
    var color: Color { Color(hex: hex) }
    var highlight: Color { Color(hex: hex.mixed(with: 0xFFFFFF, amount: 0.32)) }
    var shade: Color { Color(hex: hex.mixed(with: 0x000000, amount: 0.14)) }
    /// Outline for illustrations. Very dark colors get a lighter outline.
    var outline: Color {
        hex.luminance < 0.25
            ? Color(hex: hex.mixed(with: 0xFFFFFF, amount: 0.22))
            : Color(hex: hex.mixed(with: 0x2A1A20, amount: 0.38))
    }
}

/// Shows an item's photo if it has one, otherwise its illustration.
struct GarmentArtworkView: View {
    let item: ClothingItem
    @Environment(\.photoStore) private var photoStore

    var body: some View {
        if item.hasPhoto, let image = photoStore?.image(for: item.id) {
            if image.hasTransparency {
                // A cut-out garment: float it like the illustrations.
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .shadow(color: .black.opacity(0.14), radius: 5, y: 4)
            } else {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .clipShape(.rect(cornerRadius: 14))
            }
        } else {
            GarmentIllustration(kind: item.kind, color: item.color)
        }
    }
}

/// Flat-lay vector illustration of a garment, tinted in its color.
struct GarmentIllustration: View {
    let kind: GarmentKind
    let color: GarmentColor

    var body: some View {
        ZStack {
            GarmentShape(kind: kind)
                .fill(
                    LinearGradient(colors: fillColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                        .opacity(kind == .tights ? 0.85 : 1)
                )
            GarmentShape(kind: kind)
                .stroke(color.outline, style: StrokeStyle(lineWidth: 1.1, lineJoin: .round))
            GarmentShape(kind: kind, details: true)
                .stroke(color.outline.opacity(0.75), style: StrokeStyle(lineWidth: 0.9, lineCap: .round, lineJoin: .round))
        }
        .aspectRatio(1, contentMode: .fit)
        .shadow(color: .black.opacity(0.08), radius: 5, y: 4)
        .accessibilityHidden(true)
    }

    private var fillColors: [Color] {
        color.tone == .metallic
            ? [color.highlight, color.color, color.shade, color.color]
            : [color.highlight, color.color, color.shade]
    }
}

#Preview("All garments") {
    ScrollView {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))]) {
            ForEach(Array(GarmentKind.allCases.enumerated()), id: \.offset) { index, kind in
                VStack {
                    GarmentIllustration(kind: kind, color: GarmentColor.allCases[index % GarmentColor.allCases.count])
                        .frame(height: 70)
                    Text(kind.displayName).font(.caption2)
                }
            }
        }
        .padding()
    }
}

private extension UIImage {
    var hasTransparency: Bool {
        guard let alpha = cgImage?.alphaInfo else { return false }
        return ![.none, .noneSkipFirst, .noneSkipLast].contains(alpha)
    }
}
