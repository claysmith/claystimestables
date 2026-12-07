import SwiftUI

struct RootView: View {
    @EnvironmentObject private var theme: ThemeStore
    @Environment(\.colorScheme) private var systemColorScheme

    var body: some View {
        TabView {
            PracticeView()
                .tabItem {
                    Label("Practice", systemImage: "multiply")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }

            AboutView()
                .tabItem {
                    Label("About", systemImage: "info.circle")
                }
        }
        .preferredColorScheme(preferredColorScheme)
        .tint(palette.text)
        .toolbarBackground(palette.background, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }

    private var effectiveMode: ColorScheme {
        switch theme.preference {
        case .system: systemColorScheme
        case .light: .light
        case .dark: .dark
        }
    }

    private var palette: Palette {
        PaletteCatalog.palette(for: theme.schemeName, mode: effectiveMode)
    }

    private var preferredColorScheme: ColorScheme? {
        switch theme.preference {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
