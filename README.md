# FocusBar

[![CI](https://github.com/Cagridgnn/FocusBar/actions/workflows/ci.yml/badge.svg)](https://github.com/Cagridgnn/FocusBar/actions/workflows/ci.yml)

A Pomodoro timer that lives in the macOS menu bar.

<img src="docs/demo.gif" width="300" alt="FocusBar menu: a progress ring counts down a focus round, then switches to a green short break. A bar chart shows focus rounds for the last 7 days.">

The interface is in Turkish.

## Features

- Countdown in the menu bar, with an icon that changes between focus and break.
- Start, pause, reset and skip. Defaults: 25 min focus, 5 min short break, and a 15 min long break after every 4 focus rounds. All three are adjustable.
- A local notification when a phase ends.
- Focus rounds completed each day, kept across restarts.
- Global shortcut ⌃⌥P to start or pause from any app.
- Optional auto-start of the next phase.
- A bar chart of focus rounds over the last 7 days.
- Optional launch at login.
- Start and pause from Shortcuts, Spotlight or Siri ("FocusBar başlat"). No setup needed.

## Install

1. Download the latest `FocusBar` zip from [Releases](https://github.com/Cagridgnn/FocusBar/releases), unzip it and move `FocusBar.app` to `Applications`.
2. Open it. The app is not notarized, so macOS blocks the first launch. Go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway** next to FocusBar.
3. Allow notifications when asked.

Requires macOS 14 Sonoma or later. Runs on Apple Silicon and Intel.

## Build from source

Requires Xcode 26 or later.

```bash
git clone https://github.com/Cagridgnn/FocusBar.git
cd FocusBar
xcodebuild test -scheme FocusBar -destination 'platform=macOS'
open FocusBar.xcodeproj
```

To run it from Xcode, choose your own team under **Signing & Capabilities**.

## How it works

| File | Role |
| --- | --- |
| `PomodoroTimer.swift` | Phase state machine. Stores the phase's end time instead of counting seconds, so sleep does not skew the timer. Persists durations and the daily focus log. |
| `Notifier.swift` | Schedules and cancels the phase-end notification. |
| `TimerEffects.swift` | Watches the timer and schedules or cancels the notification, whether the change came from the menu, a shortcut or the timer ending. |
| `Intents.swift` | App Intents that expose start and pause to Shortcuts, Spotlight and Siri. |
| `TimerView.swift`, `SettingsView.swift` | SwiftUI menu bar window and settings. |

Swift 6, SwiftUI, Swift Testing, no third-party dependencies. CI runs the test suite on every push.

## Roadmap

- Homebrew cask and automatic updates.

## License

[MIT](LICENSE)
