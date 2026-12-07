import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var practice: PracticeStore
    @EnvironmentObject private var theme: ThemeStore
    @Environment(\.colorScheme) private var colorScheme

    private var palette: Palette { theme.palette(for: colorScheme) }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Settings")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(palette.text)
                    .padding(.top, 24)

                numberRangeSection
                schemeSection
                appearanceSection
                timerSection
                practiceSection
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 64)
            .frame(maxWidth: 800)
            .frame(maxWidth: .infinity)
        }
        .background(palette.background.ignoresSafeArea())
    }

    private var numberRangeSection: some View {
        section("Number Range") {
            StepperRow(
                label: "Min",
                value: practice.minFactor,
                canDecrement: practice.minFactor > 1,
                canIncrement: practice.minFactor < practice.maxFactor - 1,
                palette: palette,
                onDecrement: { practice.minFactor = max(1, practice.minFactor - 1) },
                onIncrement: {
                    practice.minFactor = min(practice.maxFactor - 1, practice.minFactor + 1)
                }
            )

            HStack {
                Text("×")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(palette.textSecondary)
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 8)

            StepperRow(
                label: "Max",
                value: practice.maxFactor,
                canDecrement: practice.maxFactor > practice.minFactor + 1,
                canIncrement: practice.maxFactor < 20,
                palette: palette,
                onDecrement: {
                    practice.maxFactor = max(practice.minFactor + 1, practice.maxFactor - 1)
                },
                onIncrement: { practice.maxFactor = min(20, practice.maxFactor + 1) }
            )
        }
    }

    private var schemeSection: some View {
        section("Color Scheme") {
            ForEach(ColorSchemeName.allCases) { option in
                optionRow(
                    title: option.label,
                    isSelected: theme.schemeName == option
                ) {
                    theme.schemeName = option
                }
            }
        }
    }

    private var appearanceSection: some View {
        section("Appearance") {
            ForEach(ThemePreference.allCases) { option in
                optionRow(
                    title: option.label,
                    isSelected: theme.preference == option
                ) {
                    theme.preference = option
                }
            }
        }
    }

    private var timerSection: some View {
        section("Timer") {
            optionRow(
                title: practice.timerEnabled ? "✓ Timer On" : "Timer Off",
                isSelected: practice.timerEnabled
            ) {
                practice.timerEnabled.toggle()
            }

            if practice.timerEnabled {
                StepperRow(
                    label: "Seconds",
                    value: practice.timerSeconds,
                    canDecrement: practice.timerSeconds > 3,
                    canIncrement: practice.timerSeconds < 30,
                    palette: palette,
                    onDecrement: { practice.timerSeconds = max(3, practice.timerSeconds - 1) },
                    onIncrement: { practice.timerSeconds = min(30, practice.timerSeconds + 1) }
                )
            }
        }
    }

    private var practiceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("Practice")

            card {
                optionRow(
                    title: practice.practiceFailed ? "✓ Practice Failed" : "Practice Failed",
                    isSelected: practice.practiceFailed
                ) {
                    practice.practiceFailed.toggle()
                }
            }

            if practice.wrongCount > 0 {
                statsBox
            }

            if !practice.wrongFacts.isEmpty || practice.practiceFailed || practice.practiceCompleted {
                Button {
                    practice.resetAll()
                } label: {
                    Text("Reset practice progress")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.incorrect)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var statsBox: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(practice.wrongCount) fact\(practice.wrongCount == 1 ? "" : "s") to practice")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(palette.text)

            ForEach(sortedActiveFacts) { fact in
                Text("\(fact.a) × \(fact.b) — \(fact.streak)/3 correct")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(palette.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(palette.backgroundElement, in: RoundedRectangle(cornerRadius: 16))
    }

    private var sortedActiveFacts: [Fact] {
        practice.activeWrongFacts.values.sorted { lhs, rhs in
            if lhs.low != rhs.low {
                return lhs.low < rhs.low
            }
            return lhs.high < rhs.high
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(palette.text)
    }

    private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .background(palette.backgroundElement)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func section<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle(title)
            card(content: content)
        }
    }

    private func optionRow(
        title: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(palette.text)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .background(isSelected ? palette.backgroundSelected : Color.clear)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
