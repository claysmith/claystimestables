import SwiftUI

struct StepperRow: View {
    let label: String
    let value: Int
    let canDecrement: Bool
    let canIncrement: Bool
    let palette: Palette
    let onDecrement: () -> Void
    let onIncrement: () -> Void

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(palette.text)

            Spacer(minLength: 16)

            HStack(spacing: 8) {
                button("−", enabled: canDecrement, action: onDecrement)

                Text("\(value)")
                    .font(.system(size: 18, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(palette.text)
                    .frame(minWidth: 28)

                button("+", enabled: canIncrement, action: onIncrement)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 8)
    }

    private func button(_ title: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(palette.text)
                .frame(width: 36, height: 36)
                .background(palette.backgroundSelected, in: Circle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.5)
    }
}

struct FilledButton: View {
    let title: String
    let palette: Palette
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(palette.text)
                .padding(.horizontal, 32)
                .padding(.vertical, 16)
                .frame(minWidth: 150)
                .background(palette.backgroundElement, in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(PressedButtonStyle())
    }
}

struct PressedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.7 : 1)
    }
}
