import SwiftUI

struct Palette: Sendable {
    let text: Color
    let background: Color
    let backgroundElement: Color
    let backgroundSelected: Color
    let textSecondary: Color
}

enum PaletteCatalog {
    static func palette(for scheme: ColorSchemeName, mode: ColorScheme) -> Palette {
        let dark = mode == .dark

        switch scheme {
        case .standard:
            return dark
                ? Palette(
                    text: Color(hex: 0xFFFFFF),
                    background: Color(hex: 0x000000),
                    backgroundElement: Color(hex: 0x212225),
                    backgroundSelected: Color(hex: 0x2E3135),
                    textSecondary: Color(hex: 0xB0B4BA)
                )
                : Palette(
                    text: Color(hex: 0x000000),
                    background: Color(hex: 0xFFFFFF),
                    backgroundElement: Color(hex: 0xF0F0F3),
                    backgroundSelected: Color(hex: 0xE0E1E6),
                    textSecondary: Color(hex: 0x60646C)
                )
        case .ocean:
            return dark
                ? Palette(
                    text: Color(hex: 0xD6E8FF),
                    background: Color(hex: 0x0D1B2A),
                    backgroundElement: Color(hex: 0x1B2D44),
                    backgroundSelected: Color(hex: 0x243B56),
                    textSecondary: Color(hex: 0x8AA9C9)
                )
                : Palette(
                    text: Color(hex: 0x1A3A5C),
                    background: Color(hex: 0xF0F7FF),
                    backgroundElement: Color(hex: 0xD6E8F9),
                    backgroundSelected: Color(hex: 0xB8D6F0),
                    textSecondary: Color(hex: 0x5A7A9A)
                )
        case .forest:
            return dark
                ? Palette(
                    text: Color(hex: 0xD4EDD4),
                    background: Color(hex: 0x0D1F14),
                    backgroundElement: Color(hex: 0x1A3324),
                    backgroundSelected: Color(hex: 0x244632),
                    textSecondary: Color(hex: 0x7AAA7A)
                )
                : Palette(
                    text: Color(hex: 0x1B3D2B),
                    background: Color(hex: 0xF0F9F0),
                    backgroundElement: Color(hex: 0xD4EDD4),
                    backgroundSelected: Color(hex: 0xB8E0B8),
                    textSecondary: Color(hex: 0x5A7A5A)
                )
        case .sunset:
            return dark
                ? Palette(
                    text: Color(hex: 0xF5E6D4),
                    background: Color(hex: 0x1F140D),
                    backgroundElement: Color(hex: 0x33261A),
                    backgroundSelected: Color(hex: 0x463324),
                    textSecondary: Color(hex: 0xAA9A8A)
                )
                : Palette(
                    text: Color(hex: 0x3D2B1B),
                    background: Color(hex: 0xFFF8F0),
                    backgroundElement: Color(hex: 0xF5E6D4),
                    backgroundSelected: Color(hex: 0xE8D0B8),
                    textSecondary: Color(hex: 0x8A7A6A)
                )
        case .midnight:
            return dark
                ? Palette(
                    text: Color(hex: 0xE6D4F5),
                    background: Color(hex: 0x140D1F),
                    backgroundElement: Color(hex: 0x261A33),
                    backgroundSelected: Color(hex: 0x332446),
                    textSecondary: Color(hex: 0xAA8ABA)
                )
                : Palette(
                    text: Color(hex: 0x2D1B3D),
                    background: Color(hex: 0xF8F0FF),
                    backgroundElement: Color(hex: 0xE6D4F5),
                    backgroundSelected: Color(hex: 0xD0B8E8),
                    textSecondary: Color(hex: 0x7A6A8A)
                )
        }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }

    static let correct = Color(hex: 0x34C759)
    static let timerWarning = Color(hex: 0xFF9F0A)
    static let incorrect = Color(hex: 0xFF3B30)
}
