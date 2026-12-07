import Combine
import SwiftUI

enum ThemePreference: String, Codable, CaseIterable, Identifiable {
    case dark
    case light
    case system

    var id: String { rawValue }

    var label: String {
        switch self {
        case .dark: "Dark"
        case .light: "Light"
        case .system: "System"
        }
    }
}

enum ColorSchemeName: String, Codable, CaseIterable, Identifiable {
    case standard = "default"
    case ocean
    case forest
    case sunset
    case midnight

    var id: String { rawValue }

    var label: String {
        switch self {
        case .standard: "Default"
        case .ocean: "Ocean"
        case .forest: "Forest"
        case .sunset: "Sunset"
        case .midnight: "Midnight"
        }
    }
}

@MainActor
final class ThemeStore: ObservableObject {
    @Published var preference: ThemePreference { didSet { save() } }
    @Published var schemeName: ColorSchemeName { didSet { save() } }

    private let defaults: UserDefaults
    private static let storageKey = "@times-tables/theme/v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if
            let data = defaults.data(forKey: Self.storageKey),
            let state = try? JSONDecoder().decode(ThemeStorageState.self, from: data)
        {
            preference = state.preference
            schemeName = state.schemeName
        } else {
            preference = .dark
            schemeName = .standard
        }
    }

    func palette(for mode: ColorScheme) -> Palette {
        PaletteCatalog.palette(for: schemeName, mode: mode)
    }

    private func save() {
        let state = ThemeStorageState(preference: preference, schemeName: schemeName)
        guard let data = try? JSONEncoder().encode(state) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }
}

private struct ThemeStorageState: Codable {
    var preference: ThemePreference
    var schemeName: ColorSchemeName
}
