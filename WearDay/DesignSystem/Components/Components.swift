import SwiftUI

/// Gold eyebrow + serif title used at the top of every screen.
struct ScreenHeader<Trailing: View>: View {
    let eyebrow: String
    let title: String
    @ViewBuilder var trailing: Trailing

    init(eyebrow: String, title: String, @ViewBuilder trailing: () -> Trailing = { EmptyView() }) {
        self.eyebrow = eyebrow
        self.title = title
        self.trailing = trailing()
    }

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Eyebrow(eyebrow)
                Text(title)
                    .font(AppFont.serif(30, relativeTo: .largeTitle))
                    .foregroundStyle(Theme.foreground)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
            trailing
        }
        .padding(.top, 8)
    }
}

/// Small uppercase gold label ("HEUTE · FREITAG", "HOSE · 2/2").
struct Eyebrow: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text.uppercased())
            .font(AppFont.sans(11, weight: .bold, relativeTo: .caption))
            .tracking(1.4)
            .foregroundStyle(Theme.gold)
    }
}

/// Selectable pill used for filters and form options.
struct Chip: View {
    let title: String
    var symbol: String?
    var isSelected = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let symbol { Image(systemName: symbol).imageScale(.small) }
                Text(title)
            }
            .font(AppFont.sans(13, weight: .medium, relativeTo: .subheadline))
            .padding(.horizontal, 13)
            .padding(.vertical, 7)
            .foregroundStyle(isSelected ? .white : Theme.foreground)
            .background {
                Capsule().fill(isSelected ? AnyShapeStyle(Theme.roseGradient) : AnyShapeStyle(Theme.secondary))
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Glass search field.
struct SearchField: View {
    @Binding var text: String
    var prompt = "Suchen"

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(Theme.muted)
            TextField(prompt, text: $text)
                .font(AppFont.sans(15))
                .foregroundStyle(Theme.foreground)
                .submitLabel(.search)
                .autocorrectionDisabled()
            if !text.isEmpty {
                Button("Löschen", systemImage: "xmark.circle.fill") { text = "" }
                    .labelStyle(.iconOnly)
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .glassEffect(.regular, in: .capsule)
    }
}

/// The stylist's speech bubble.
struct TipBanner: View {
    let text: String
    var symbol = "sparkles"
    var onDismiss: (() -> Void)?

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.gold)
                .symbolEffect(.pulse, options: .nonRepeating)
            Text(text)
                .font(AppFont.sans(13, relativeTo: .footnote))
                .foregroundStyle(Theme.foreground)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let onDismiss {
                Button("Schliessen", systemImage: "xmark", action: onDismiss)
                    .labelStyle(.iconOnly)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Theme.muted)
                    .padding(4)
            }
        }
        .padding(14)
        .glassEffect(.regular.tint(Theme.secondary.opacity(0.5)), in: .rect(cornerRadius: 20))
    }
}

/// Section title inside screens and sheets.
struct SectionTitle: View {
    let title: String
    var trailing: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(AppFont.serif(20, weight: .semibold, relativeTo: .title3))
                .foregroundStyle(Theme.foreground)
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(AppFont.sans(12, relativeTo: .caption))
                    .foregroundStyle(Theme.muted)
            }
        }
    }
}

/// Weather + occasion summary capsule.
struct WeatherBadge: View {
    let weather: Weather
    var occasion: Occasion?

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: weather.condition.symbol)
                .symbolRenderingMode(.multicolor)
            Text("\(weather.temperature)°C")
                .contentTransition(.numericText())
            if let occasion {
                Circle().fill(Theme.border).frame(width: 4, height: 4)
                Text(occasion.displayName)
            }
        }
        .font(AppFont.sans(12, weight: .medium, relativeTo: .caption))
        .foregroundStyle(Theme.muted)
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
    }
}

/// Wardrobe grid tile.
struct ItemTile: View {
    let item: ClothingItem
    var badge: String?
    var isDimmed = false

    var body: some View {
        VStack(spacing: 8) {
            GarmentArtworkView(item: item)
                .padding(14)
                .frame(maxWidth: .infinity)
                .aspectRatio(1, contentMode: .fit)
                .background(Theme.artworkBackdrop, in: .rect(cornerRadius: 18))
                .overlay(alignment: .topTrailing) {
                    if item.isFavorite {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(Theme.primary)
                            .padding(7)
                    }
                }
                .overlay(alignment: .bottom) {
                    if let badge {
                        Text(badge)
                            .font(AppFont.sans(10, weight: .bold, relativeTo: .caption2))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Theme.roseGradient, in: .capsule)
                            .padding(6)
                    }
                }
            Text(item.name)
                .font(AppFont.sans(12, weight: .medium, relativeTo: .caption))
                .foregroundStyle(Theme.foreground)
                .lineLimit(2, reservesSpace: true)
                .multilineTextAlignment(.center)
        }
        .padding(8)
        .cardStyle(radius: 22, shadow: false)
        .opacity(isDimmed ? 0.45 : 1)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(item.name), \(item.kind.displayName), \(item.color.displayName)")
    }
}

/// Wraps children onto new lines, like text.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(width: proposal.width ?? .infinity, subviews: subviews)
        return CGSize(width: proposal.width ?? rows.map(\.width).max() ?? 0, height: rows.last.map { $0.y + $0.height } ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for row in arrange(width: bounds.width, subviews: subviews) {
            var x = bounds.minX
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(at: CGPoint(x: x, y: bounds.minY + row.y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
        }
    }

    private struct Row { var indices: [Int] = []; var y: CGFloat = 0; var width: CGFloat = 0; var height: CGFloat = 0 }

    private func arrange(width: CGFloat, subviews: Subviews) -> [Row] {
        var rows: [Row] = [Row()]
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            if rows[rows.count - 1].width + size.width > width, !rows[rows.count - 1].indices.isEmpty {
                let last = rows[rows.count - 1]
                rows.append(Row(y: last.y + last.height + spacing))
            }
            rows[rows.count - 1].indices.append(index)
            rows[rows.count - 1].width += size.width + spacing
            rows[rows.count - 1].height = max(rows[rows.count - 1].height, size.height)
        }
        return rows
    }
}
