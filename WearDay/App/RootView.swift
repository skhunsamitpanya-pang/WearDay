import SwiftUI

/// App shell: one tab per registered feature plus the floating glass tab bar.
struct RootView: View {
    let container: AppContainer
    @Bindable private var router: AppRouter

    private let tabs: [FeatureDescriptor]
    private let primaryAction: FeatureDescriptor?

    init(container: AppContainer) {
        self.container = container
        _router = Bindable(container.router)
        tabs = FeatureRegistry.all.filter { $0.placement == .tab }
        primaryAction = FeatureRegistry.all.first { $0.placement == .primaryAction }
    }

    var body: some View {
        TabView(selection: $router.selectedTab) {
            ForEach(tabs) { feature in
                Tab(feature.title, systemImage: feature.symbol, value: feature.id) {
                    feature.makeView(container)
                        .toolbarVisibility(.hidden, for: .tabBar)
                        .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: FloatingTabBar.height) }
                }
            }
        }
        .overlay(alignment: .bottom) {
            FloatingTabBar(
                tabs: FeatureRegistry.all,
                selection: $router.selectedTab,
                onPrimaryAction: { router.isPrimaryActionPresented = true }
            )
            .ignoresSafeArea(.keyboard)
        }
        .sheet(isPresented: $router.isPrimaryActionPresented) {
            primaryAction?.makeView(container)
        }
        .environment(\.photoStore, container.photos)
    }
}

#Preview {
    RootView(container: .preview())
}
