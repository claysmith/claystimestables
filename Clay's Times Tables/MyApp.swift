import SwiftUI

@main
struct MyApp: App {
    // App-level ownership keeps every scene/window on the same persisted state.
    @StateObject private var theme = ThemeStore()
    @StateObject private var practice = PracticeStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(theme)
                .environmentObject(practice)
        }
    }
}
