import SwiftUI

@main
struct WearDayApp: App {
    @State private var container: AppContainer

    init() {
        FontRegistrar.registerBundledFonts()
        _container = State(initialValue: AppContainer.live())
    }

    var body: some Scene {
        WindowGroup {
            RootView(container: container)
                .environment(\.locale, .wearDay)
                .tint(Theme.primary)
        }
    }
}
