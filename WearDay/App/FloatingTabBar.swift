import SwiftUI

/// Floating Liquid Glass pill with a raised rosé action button in the middle.
struct FloatingTabBar: View {
    static let height: CGFloat = 78

    let tabs: [FeatureDescriptor]
    @Binding var selection: FeatureID
    var onPrimaryAction: () -> Void

    @Namespace private var selectionNamespace

    var body: some View {
        HStack(spacing: 2) {
            ForEach(tabs) { feature in
                switch feature.placement {
                case .tab: tabButton(feature)
                case .primaryAction: actionButton(feature)
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .glassEffect(.regular.interactive(), in: .capsule)
        .shadow(color: Theme.shadow, radius: 16, y: 8)
        .padding(.horizontal, 16)
        .padding(.bottom, 2)
    }

    private func tabButton(_ feature: FeatureDescriptor) -> some View {
        let isSelected = selection == feature.id
        return Button {
            withAnimation(.snappy(duration: 0.3)) { selection = feature.id }
        } label: {
            VStack(spacing: 3) {
                Image(systemName: isSelected ? (feature.selectedSymbol ?? feature.symbol) : feature.symbol)
                    .font(.system(size: 18, weight: .medium))
                    .frame(height: 22)
                    .symbolEffect(.bounce.down, value: isSelected)
                Text(feature.title)
                    .font(AppFont.sans(10, weight: .semibold, relativeTo: .caption2))
                    .lineLimit(1)
            }
            .foregroundStyle(isSelected ? Theme.primary : Theme.muted)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background {
                if isSelected {
                    Capsule()
                        .fill(Theme.primary.opacity(0.12))
                        .matchedGeometryEffect(id: "selection", in: selectionNamespace)
                }
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isSelected)
        .accessibilityLabel(feature.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func actionButton(_ feature: FeatureDescriptor) -> some View {
        Button(action: onPrimaryAction) {
            Image(systemName: feature.symbol)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 54, height: 54)
                .background(Theme.roseGradient, in: .circle)
                .overlay(Circle().strokeBorder(.white.opacity(0.35), lineWidth: 1))
                .shadow(color: Theme.shadow, radius: 10, y: 6)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 6)
        .offset(y: -16)
        .accessibilityLabel(feature.title)
    }
}
