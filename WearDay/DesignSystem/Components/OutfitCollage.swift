import SwiftUI

/// Flat-lay arrangement of an outfit's pieces, like on a bed.
struct OutfitCollage: View {
    let items: [ClothingItem]

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                ForEach(placements(in: size), id: \.item.id) { placement in
                    GarmentArtworkView(item: placement.item)
                        .frame(width: placement.side, height: placement.side)
                        .position(placement.center)
                        .zIndex(placement.z)
                }
            }
        }
        .aspectRatio(0.82, contentMode: .fit)
        .accessibilityLabel(items.map(\.name).joined(separator: ", "))
    }

    private struct Placement {
        let item: ClothingItem
        let center: CGPoint
        let side: CGFloat
        let z: Double
    }

    private func placements(in size: CGSize) -> [Placement] {
        let w = size.width, h = size.height
        var result: [Placement] = []
        var smallIndex = 0
        let hasOuterwear = items.contains { $0.category == .outerwear }

        func add(_ item: ClothingItem, _ x: CGFloat, _ y: CGFloat, _ scale: CGFloat, z: Double) {
            result.append(Placement(item: item, center: CGPoint(x: w * x, y: h * y), side: w * scale, z: z))
        }

        for item in items {
            switch item.category {
            case .outerwear: add(item, 0.30, 0.27, 0.5, z: 0)
            case .top: add(item, hasOuterwear ? 0.42 : 0.36, 0.28, 0.48, z: 1)
            case .dress: add(item, hasOuterwear ? 0.44 : 0.38, 0.45, 0.66, z: 1)
            case .bottom: add(item, 0.36, 0.68, 0.5, z: 2)
            case .legwear: add(item, 0.18, 0.74, 0.32, z: 0.5)
            case .shoes: add(item, 0.76, 0.85, 0.3, z: 3)
            case .bag: add(item, 0.78, 0.56, 0.32, z: 3)
            case .jewelry, .accessory:
                add(item, 0.8, 0.13 + CGFloat(smallIndex) * 0.17, 0.22, z: 4)
                smallIndex += 1
            }
        }
        return result
    }
}

/// Grid card for a saved outfit.
struct OutfitCard: View {
    let outfit: Outfit
    let items: [ClothingItem]
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            OutfitCollage(items: items)
                .padding(12)
                .background(Theme.artworkBackdrop, in: .rect(cornerRadius: 18))
                .overlay(alignment: .topLeading) {
                    if outfit.isFavorite {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.primary)
                            .padding(9)
                    }
                }
            VStack(alignment: .leading, spacing: 2) {
                Eyebrow(subtitle ?? outfit.occasion.displayName)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Text(outfit.name)
                    .font(AppFont.serif(17, weight: .semibold, relativeTo: .headline))
                    .foregroundStyle(Theme.foreground)
                    .lineLimit(1)
            }
            .padding(.horizontal, 4)
        }
        .padding(8)
        .cardStyle(radius: 22, shadow: false)
        .accessibilityElement(children: .combine)
    }
}
