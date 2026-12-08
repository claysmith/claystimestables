# AGENTS.md

Guidance for coding agents working in this repository.

## What this is

Clay's Times Tables is a native SwiftUI multiplication-practice app. It is a port
of the Expo/React Native version that lived at `../../expo/claystimestables`
(that source tree is not part of this checkout).

- App target: `Clay's Times Tables`; test target: `Clay's Times TablesTests`
- Bundle identifier: `com.claysmithr.times-tables`
- Development team: `CG5C4WJAD8` (automatic signing)
- Deployment target: iOS 27.2, iPhone and iPad
- iPhone is portrait-only; iPad declares all four orientations for multitasking
- The SDK also declares visionOS support; iOS-only APIs must stay guarded
- No third-party dependencies, no CI

## Build and run

Requires Xcode 27.2 or later. The project uses Xcode's JSON project format
(`project.xcproj`), not a classic `project.pbxproj`.

```bash
# Compile check (works without a booted simulator)
xcodebuild -project "Clay's Times Tables.xcodeproj" \
  -scheme "Clay's Times Tables" \
  -destination 'generic/platform=iOS Simulator' build
```

For normal development, open `Clay's Times Tables.xcodeproj` in Xcode and press
Run. To run from the command line, choose a simulator that exists locally:

```bash
xcrun simctl list devices available
xcodebuild -project "Clay's Times Tables.xcodeproj" \
  -scheme "Clay's Times Tables" \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' build
```

Run the unit tests with:

```bash
xcodebuild test -project "Clay's Times Tables.xcodeproj" \
  -scheme "Clay's Times Tables" \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

The test target covers fact normalization, streak/completion transitions,
range filtering, persistence compatibility, timer clamping, and answer
sanitization. UI flows still need a manual simulator pass.

## Repository map

```
Clay's Times Tables/
├── MyApp.swift                 @main entry point + app-level shared stores
├── RootView.swift              TabView, tint/tab bar styling
├── Models/
│   ├── AnswerInput.swift       Unicode-to-ASCII, 4-digit answer normalizer
│   ├── Fact.swift              Codable fact, normalized "a×b" key
│   ├── PracticeStore.swift     Wrong facts, range, timer, quiz-mode persistence
│   └── ThemeStore.swift        Appearance and color-scheme persistence
├── Theme/
│   └── Theme.swift             Palette catalog, hex colors, semantic colors
├── Views/
│   ├── PracticeView.swift      Quiz, timer, feedback, mastered/empty screens
│   ├── SettingsView.swift      Range, schemes, appearance, timer, progress
│   └── AboutView.swift         About text and website link
├── Components/
│   └── Controls.swift          StepperRow, FilledButton, PressedButtonStyle
├── Assets.xcassets             App icon, launch icon, accent color
├── PrivacyInfo.xcprivacy       UserDefaults required-reason declaration
└── LaunchScreen.storyboard     Black launch screen with the app mark

Tests/
└── PracticeStoreTests.swift    Store and answer-input tests
```

## Architecture

- `MyApp` owns `ThemeStore` and `PracticeStore` as app-level `@StateObject`s and
  injects them into every window. Keeping them at app level is required so
  multiple iPad windows share one store instead of overwriting each other's
  persisted progress.
- `RootView` reads `ThemeStore` from the environment and owns only the tab
  layout and preferred color scheme.
- `PracticeView` owns ephemeral quiz state (`num1`, `num2`, `answer`,
  `correctCount`, `totalCount`, `timeLeft`, `submitted`, `allDone`). This state
  is intentionally not persisted; relaunching the app starts a fresh score.
- `SettingsView` and `AboutView` only read/write the two stores.
- `PracticeStore` and `ThemeStore` are `@MainActor` `ObservableObject`s. Every
  `@Published` property has a `didSet` that writes the whole state snapshot to
  `UserDefaults` as JSON.
- `RootView` derives the tab bar/tint palette from the theme preference
  manually. Child views derive their palette from `@Environment(\.colorScheme)`
  plus `theme.palette(for:)`.
- Reusable controls receive a `Palette` explicitly. Views should not hardcode
  colors aside from the semantic `.correct`, `.incorrect`, and `.timerWarning`
  defined in `Theme.swift`.

### Quiz rules

- A random factor pair (`minFactor...maxFactor`) starts each question.
- Submit records a total, increments the score when correct, and is blocked
  while empty or already submitted.
- A wrong answer, including a timer timeout, calls `PracticeStore.addWrong`,
  which inserts the fact or resets its streak to 0.
- When `practiceFailed` is on, questions are drawn from `activeWrongFacts`;
  each correct answer increments that fact's streak and the fact is removed at
  3. `practiceCompleted` becomes true only when the last tracked fact is
  removed. The "All mastered!" screen requires both `practiceCompleted` and
  `allDone`, so enabling Practice Failed with no facts shows the neutral
  "No facts to practice" screen instead.
- If range filtering leaves tracked facts outside the current range,
  `wrongCount` is zero but `practiceCompleted` stays false; the empty screen
  tells the user to adjust the range in Settings.
- "Normal practice" on either summary screen clears `allDone` and resumes random
  questions, but leaves `practiceFailed` on so new mistakes are tracked again.
- Changing the factor range starts a new random question. Changing timer
  settings resets the timer.
- The timer is driven by `.task(id: timerTaskID)`; the ID includes the question
  ID, timer settings, and submission state. Keep this ID complete if you touch
  the timer, otherwise stale tasks can survive a state change. `runTimer` must
  also guard `isPracticeSummaryScreen` so the timer cannot time out while the
  empty or mastered screen is visible.
- `AnswerInput.sanitize` normalizes any Unicode decimal digit to ASCII and
  caps answers at 4 digits. Do not use `Character.isNumber` alone because it
  accepts non-ASCII numerals that `Int(_:)` rejects.

### Persistence contract

`UserDefaults` keys intentionally match the Expo app. Do not rename them.

| Key | Codable fields |
| --- | --- |
| `@times-tables/practice/v1` | `wrongFacts`, `practiceFailed`, `practiceCompleted`, `minFactor`, `maxFactor`, `timerEnabled`, `timerSeconds` |
| `@times-tables/theme/v1` | `preference`, `schemeName` |

Invariants enforced on load:

- `minFactor >= 1`, `maxFactor <= 20`, `minFactor < maxFactor`
- facts are limited to factors `1...20` and `streak >= 0`
- `timerSeconds` is clamped to `3...30`
- `practiceCompleted` is accepted only when `wrongFacts` is empty
- fact keys are normalized with the Unicode multiplication sign:
  `"\(min(a, b))×\(max(a, b))"`. Note the `×`, not `x`.
- `activeWrongFacts` requires both factors to be inside the current range.

`resetAll()` clears tracked facts, `practiceFailed`, and `practiceCompleted`; it
deliberately does not reset the number range, timer, or theme.

If the persisted schema must change, keep the existing keys and add decoding
fallbacks. `practiceCompleted` is optional in `PracticeStorageState` so data
written before that field existed still loads. `ThemeStorageState` still
requires all fields; adding a non-optional property there will discard existing
saved data.

## Conventions

- Follow the existing Swift style: 4-space indentation, modern Swift syntax,
  one primary type per file, small private computed view properties.
- Match the existing visual language: custom cards with 16-point corners,
  8-point buttons, 24-point horizontal padding, content capped at 800 points.
  Avoid `Form`, `List`, and stock button styling; the app intentionally uses
  custom controls for visual parity with the Expo version.
- Use `palette.text`, `palette.textSecondary`, `palette.background`,
  `palette.backgroundElement`, and `palette.backgroundSelected` rather than
  system foreground/background colors.
- New color schemes require a `ColorSchemeName` case, a `label`, and both dark
  and light entries in `PaletteCatalog`. Settings uses `allCases`, so no extra
  wiring is needed.
- Keep range/timer limits enforced in both the UI and `PracticeStore`.
- Guard UIKit-only APIs with `#if os(iOS)`; the target also declares visionOS
  support. macOS is intentionally not supported.
- The app's `PrivacyInfo.xcprivacy` declares app-only `UserDefaults` access
  (`CA92.1`). Keep it in the app target if new required-reason APIs are added.
- Keep `README.md` in sync when features, persistence, or build requirements
  change.

## Working with the Xcode project

- Sources are included through folder references on `Clay's Times Tables` and
  `Tests`. Adding a `.swift` file anywhere under those folders is enough; there
  is no `project.pbxproj` to edit.
- Prefer changing the project through Xcode 27.2. If editing
  `project.xcproj` manually, preserve its trailing commas and JSON structure.
- The shared scheme `Clay's Times Tables.xcscheme` includes the test target.
  Keep its blueprint identifiers in sync with `project.xcproj` if targets
  change.
- Do not rename the project, target, or scheme: the build commands in this
  file and the Xcode project setup depend on `Clay's Times Tables`.
- Do not change the bundle identifier, development team, marketing version, or
  deployment target without an explicit request.
- The app icon is a single 1024×1024 universal image; the launch icon has
  1x/2x/3x assets. `LaunchScreen.storyboard` is referenced by the
  `INFOPLIST_KEY_UILaunchStoryboardName` build setting.
- Do not commit build products, DerivedData, or `.DS_Store`.

## Manual verification checklist

Run through the following after UI, quiz, timer, or persistence changes:

1. Build and unit tests succeed with the commands above.
2. A correct answer updates the score; a wrong answer shows the correct answer
   and is tracked in Settings.
3. Timer on: bar counts down green → yellow → red; timeout records a wrong
   answer; changing seconds resets the bar.
4. Range changes take effect immediately and restrict tracked-fact practice.
5. Practice Failed mode asks tracked facts, clears a fact after 3 correct
   answers, and shows "All mastered!" only after the last fact is cleared.
6. Enabling Practice Failed with no tracked facts shows "No facts to practice,"
   not "All mastered!"; narrowing the range so saved facts fall outside it also
   shows the range-specific empty message.
7. "Normal practice" leaves Practice Failed enabled and resumes random
   questions.
8. Relaunch preserves range, timer, tracked facts, completion state, color
   scheme, and appearance.
9. Check all five schemes in light and dark, plus System appearance.
10. Check iPhone and iPad layouts, including iPad landscape and upside-down
    orientations, the numeric keyboard, and the keyboard "Submit" toolbar
    button.
