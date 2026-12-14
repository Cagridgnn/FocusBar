# PomoCommit

[![CI](https://github.com/Cagridgnn/PomoCommit/actions/workflows/ci.yml/badge.svg)](https://github.com/Cagridgnn/PomoCommit/actions/workflows/ci.yml)

A macOS menu bar app that combines a Pomodoro timer with your daily GitHub contributions, so focus time and shipped work sit side by side.

The interface is in Turkish.

## Features

- Countdown in the menu bar, with an icon that changes between focus and break.
- Start, pause, reset and skip. Defaults: 25 min focus, 5 min short break, and a 15 min long break after every 4 focus rounds. All three are adjustable.
- A local notification when a phase ends.
- Focus rounds completed today and this week, kept across restarts.
- Today's GitHub contributions, your current streak and a 7-day bar chart.
- GitHub data refreshes every 30 minutes and whenever the menu opens. Without internet the last data stays on screen.
- Optional launch at login.

## Install

1. Download `PomoCommit-v1.0.0.zip` from [Releases](https://github.com/Cagridgnn/PomoCommit/releases), unzip it and move `PomoCommit.app` to `Applications`.
2. Open it. The app is not notarized, so macOS blocks the first launch. Go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway** next to PomoCommit.
3. Allow notifications when asked.

Requires macOS 14 Sonoma or later. Runs on Apple Silicon and Intel.

## Connect GitHub

1. On GitHub: **Settings → Developer settings → Personal access tokens → Fine-grained tokens → Generate new token**.
2. Name it, pick an expiration and choose **Public repositories (read-only)**. No extra permissions are needed.
3. In PomoCommit open **Ayarlar…** (Settings), enter your username, paste the token and click **Kaydet** (Save).

The token is stored only in the macOS Keychain. It is never written to UserDefaults, logs or the repository. When it expires the app asks you to renew it.

Contributions from private repositories show up only if your GitHub profile is set to show private contribution counts.

## Build from source

Requires Xcode 26 or later.

```bash
git clone https://github.com/Cagridgnn/PomoCommit.git
cd PomoCommit
xcodebuild test -scheme PomoCommit -destination 'platform=macOS'
open PomoCommit.xcodeproj
```

To run it from Xcode, choose your own team under **Signing & Capabilities**.

## How it works

| File | Role |
| --- | --- |
| `PomodoroTimer.swift` | Phase state machine. Stores the phase's end time instead of counting seconds, so sleep does not skew the timer. Persists durations and the daily focus log. |
| `GitHubService.swift` | Fetches the contribution calendar from the GitHub GraphQL API with `URLSession` and `async/await`. |
| `ContributionStats.swift` | Today's count, streak and the last 7 days, calculated from the calendar. |
| `KeychainStore.swift` | Saves, reads and deletes the token with the Security framework. |
| `Notifier.swift` | Schedules and cancels the phase-end notification. |
| `TimerView.swift`, `SettingsView.swift` | SwiftUI menu bar window and settings. |

Swift 6, SwiftUI, Swift Charts, Swift Testing, no third-party dependencies. CI runs the test suite on every push. Network tests use sample JSON, never a real token.

## Roadmap

- A weekly report that plots focus rounds and contributions together.
- A "Start Pomodoro" action for Shortcuts through App Intents.
- Homebrew cask and automatic updates.

## License

[MIT](LICENSE)
