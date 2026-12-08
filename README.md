# Clay's Times Tables (SwiftUI)

Native SwiftUI port of the Expo app originally at `../../expo/claystimestables`
(that source tree is not part of this checkout).

## Features

- Random multiplication quiz with a configurable factor range (1–20)
- Submit by button; numeric keyboard with a keyboard "Submit" action
- Running score (correct / total / percentage)
- Optional countdown timer (3–30 seconds) with a green → yellow → red bar
- Wrong-answer tracking with 3-in-a-row mastery and a **Practice Failed** mode
- "All mastered!" screen after the last tracked fact is cleared; a neutral empty state otherwise
- Five color schemes (Default, Ocean, Forest, Sunset, Midnight), each with light and dark variants
- Dark / Light / System appearance override
- Practice progress and theme choices persist across launches via `UserDefaults`
- App icon and black launch screen matching the Expo splash

## Project structure

```
Clay's Times Tables/
├── MyApp.swift              App entry point + shared stores
├── RootView.swift           TabView + preferred color scheme
├── Models/
│   ├── AnswerInput.swift    Unicode-digit answer normalizer
│   ├── Fact.swift           Codable fact, normalized "a×b" keys
│   ├── PracticeStore.swift  Wrong facts, range, timer, persistence
│   └── ThemeStore.swift     Appearance + color scheme, persistence
├── Theme/
│   └── Theme.swift          Palette catalog and hex colors
├── Views/
│   ├── PracticeView.swift   Quiz, timer, feedback, mastered/empty states
│   ├── SettingsView.swift   Range, schemes, appearance, timer, practice
│   └── AboutView.swift      App info + website link
├── Components/
│   └── Controls.swift       Stepper row, filled button
├── Assets.xcassets          App icon, launch icon, accent color
├── PrivacyInfo.xcprivacy    Required-reason API privacy manifest
└── LaunchScreen.storyboard  Black launch screen with the app mark

Tests/
└── PracticeStoreTests.swift Store and answer-input unit tests
```

## Persistence

`UserDefaults` stores two JSON blobs, matching the Expo app's keys:

| Key | Contents |
| --- | --- |
| `@times-tables/practice/v1` | wrong facts, practice/completion mode, number range, timer config |
| `@times-tables/theme/v1` | appearance preference + color scheme name |

The stores decode once at launch, validate the values, and save on every change.
Facts are keyed as `low×high`, so `2×5` and `5×2` share one entry. Range filtering
checks both factors, so a fact stored as `7×3` is excluded when the range starts at 5.

## Build

Requires Xcode 27.2 or later. Open `Clay's Times Tables.xcodeproj` in Xcode and
run, or:

```bash
xcodebuild -project "Clay's Times Tables.xcodeproj" \
  -scheme "Clay's Times Tables" \
  -destination 'generic/platform=iOS Simulator' build
```

The app targets iOS 27.2 (and visionOS), uses bundle identifier
`com.claysmithr.times-tables`, and is portrait-only on iPhone. iPad supports all
orientations so it can participate in iPad multitasking. Signing uses automatic
signing with the template's development team.

Run the unit tests with:

```bash
xcodebuild test -project "Clay's Times Tables.xcodeproj" \
  -scheme "Clay's Times Tables" \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

The project uses Xcode's JSON project format (`project.xcproj`). App sources
are included through a folder reference, so new Swift files can be added
anywhere under `Clay's Times Tables/`; tests belong under `Tests/`.
