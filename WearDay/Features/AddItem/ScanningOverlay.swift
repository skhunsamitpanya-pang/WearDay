import SwiftUI

/// A light beam sweeping over the photo while it is being recognized.
struct ScanningOverlay: View {
    @State private var isAtBottom = false

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                Rectangle().fill(.black.opacity(0.12))
                LinearGradient(
                    colors: [Theme.primary.opacity(0), Theme.primary.opacity(0.35), .white.opacity(0.9)],
                    startPoint: .top, endPoint: .bottom
                )
                .frame(height: 70)
                .overlay(alignment: .bottom) { Rectangle().fill(.white).frame(height: 2).shadow(color: Theme.primary, radius: 6) }
                .offset(y: isAtBottom ? proxy.size.height - 70 : -70)
                corners.padding(14)
            }
            .clipped()
        }
        .overlay(alignment: .bottom) {
            Label("Scanning …", systemImage: "sparkles")
                .font(AppFont.sans(13, weight: .semibold))
                .foregroundStyle(Theme.foreground)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .glassEffect(.regular, in: .capsule)
                .padding(12)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) { isAtBottom = true }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Scanning photo")
    }

    /// Viewfinder brackets in the four corners.
    private var corners: some View {
        Canvas { context, size in
            let length: CGFloat = 26
            var path = Path()
            for (x, y, dx, dy) in [(0.0, 0.0, 1.0, 1.0), (size.width, 0, -1, 1), (0, size.height, 1, -1), (size.width, size.height, -1, -1)] {
                path.move(to: CGPoint(x: x, y: y + dy * length))
                path.addLine(to: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x + dx * length, y: y))
            }
            context.stroke(path, with: .color(.white), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
        }
    }
}
