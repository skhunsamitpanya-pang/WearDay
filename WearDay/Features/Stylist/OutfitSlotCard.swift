import SwiftUI

/// One slot on the outfit board: kind + counter, ‹ / › arrows and swipe,
/// "✨ KI ersetzen" and "Im Schrank wählen".
struct OutfitSlotCard: View {
    let item: ClothingItem?
    let header: String
    let direction: StepDirection
    let canCycle: Bool
    let isReplacing: Bool
    var isCompact = false
    var onCycle: (StepDirection) -> Void
    var onReplaceWithAI: () -> Void
    var onPick: () -> Void
    var onRemove: (() -> Void)?

    @State private var dragOffset: CGFloat = 0

    private var height: CGFloat {
        if isCompact { return 150 }
        return item?.category == .shoes ? 140 : 196
    }

    var body: some View {
        ZStack {
            artwork
                .offset(x: dragOffset * 0.4)
                .padding(.horizontal, isCompact ? 34 : 52)
                .padding(.top, isCompact ? 30 : 36)
                .padding(.bottom, isCompact ? 34 : 30)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .clipped()
        .overlay(alignment: .topLeading) { headerLabel }
        .overlay(alignment: .topTrailing) { aiButton }
        .overlay(alignment: .leading) { arrow(.previous) }
        .overlay(alignment: .trailing) { arrow(.next) }
        .overlay(alignment: .bottom) { footer }
        .overlay { if isReplacing { thinkingOverlay } }
        .cardStyle()
        .contentShape(.rect(cornerRadius: Theme.cardRadius))
        .gesture(swipeGesture)
        .contextMenu {
            Button("Im Schrank wählen", systemImage: "hanger", action: onPick)
            Button("KI ersetzen", systemImage: "sparkles", action: onReplaceWithAI)
            if let onRemove {
                Button("Aus Outfit entfernen", systemImage: "minus.circle", role: .destructive, action: onRemove)
            }
        }
        .sensoryFeedback(.selection, trigger: item?.id)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(header), \(item?.name ?? "leer")")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: onCycle(.next)
            case .decrement: onCycle(.previous)
            @unknown default: break
            }
        }
    }

    // MARK: Parts

    @ViewBuilder
    private var artwork: some View {
        if let item {
            GarmentArtworkView(item: item)
                .id(item.id)
                .transition(.push(from: direction == .next ? .trailing : .leading))
        } else {
            Image(systemName: "questionmark.circle")
                .font(.largeTitle)
                .foregroundStyle(Theme.border)
        }
    }

    private var headerLabel: some View {
        Eyebrow(header)
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .contentTransition(.numericText())
            .padding(.leading, 14)
            .padding(.trailing, isCompact ? 46 : 124)
            .padding(.top, 13)
    }

    private var aiButton: some View {
        Button(action: onReplaceWithAI) {
            HStack(spacing: 4) {
                Image(systemName: "sparkles")
                if !isCompact { Text("KI ersetzen") }
            }
            .font(AppFont.sans(11, weight: .semibold, relativeTo: .caption))
            .foregroundStyle(Theme.foreground)
            .padding(.horizontal, isCompact ? 8 : 10)
            .padding(.vertical, 6)
            .glassEffect(.regular.tint(Theme.secondary.opacity(0.7)).interactive(), in: .capsule)
        }
        .buttonStyle(.plain)
        .disabled(isReplacing)
        .padding(.trailing, 9)
        .padding(.top, 8)
        .accessibilityLabel("Mit KI ersetzen")
    }

    private func arrow(_ direction: StepDirection) -> some View {
        Button {
            onCycle(direction)
        } label: {
            Image(systemName: direction == .previous ? "chevron.left" : "chevron.right")
                .font(.system(size: isCompact ? 11 : 13, weight: .semibold))
                .foregroundStyle(Theme.foreground)
                .frame(width: isCompact ? 28 : 34, height: isCompact ? 28 : 34)
                .glassEffect(.regular.interactive(), in: .circle)
        }
        .buttonStyle(.plain)
        .opacity(canCycle ? 1 : 0.35)
        .disabled(!canCycle)
        .padding(.horizontal, isCompact ? 6 : 10)
        .accessibilityLabel(direction == .previous ? "Vorheriges Teil" : "Nächstes Teil")
    }

    private var footer: some View {
        HStack(alignment: .lastTextBaseline) {
            Text(item?.name ?? "Teil fehlt")
                .font(AppFont.sans(12, relativeTo: .caption))
                .foregroundStyle(Theme.muted)
                .lineLimit(1)
                .contentTransition(.opacity)
            Spacer(minLength: 6)
            Button(isCompact ? "Wählen" : "Im Schrank wählen", action: onPick)
                .font(AppFont.sans(11, weight: .semibold, relativeTo: .caption))
                .foregroundStyle(Theme.primaryDeep)
                .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 10)
    }

    private var thinkingOverlay: some View {
        RoundedRectangle(cornerRadius: Theme.cardRadius)
            .fill(.ultraThinMaterial)
            .overlay {
                VStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .font(.title2)
                        .foregroundStyle(Theme.gold)
                        .symbolEffect(.variableColor.iterative, options: .repeating)
                    Text("Stylistin sucht …")
                        .font(AppFont.sans(12, weight: .medium, relativeTo: .caption))
                        .foregroundStyle(Theme.muted)
                }
            }
            .transition(.opacity)
    }

    private var swipeGesture: HorizontalSwipeGesture {
        HorizontalSwipeGesture(
            onChanged: { translation in
                if canCycle { dragOffset = translation }
            },
            onEnded: { translation in
                if canCycle, abs(translation) > 50 {
                    onCycle(translation < 0 ? .next : .previous)
                }
                withAnimation(.snappy) { dragOffset = 0 }
            }
        )
    }
}
