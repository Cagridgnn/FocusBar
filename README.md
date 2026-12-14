# PomoCommit

[![CI](https://github.com/Cagridgnn/PomoCommit/actions/workflows/ci.yml/badge.svg)](https://github.com/Cagridgnn/PomoCommit/actions/workflows/ci.yml)

A Pomodoro timer that lives in the macOS menu bar.

The interface is in Turkish.

## Features

- Countdown in the menu bar, with an icon that changes between focus and break.
- Start, pause, reset and skip. Defaults: 25 min focus, 5 min short break, and a 15 min long break after every 4 focus rounds. All three are adjustable.
- A local notification when a phase ends.
- Focus rounds completed today and this week, kept across restarts.
- Optional launch at login.

## Install

1. Download `PomoCommit-v1.0.0.zip` from [Releases](https://github.com/Cagridgnn/PomoCommit/releases), unzip it and move `PomoCommit.app` to `Applications`.
2. Open it. The app is not notarized, so macOS blocks the first launch. Go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway** next to PomoCommit.
3. Allow notifications when asked.

Requires macOS 14 Sonoma or later. Runs on Apple Silicon and Intel.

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
| `Notifier.swift` | Schedules and cancels the phase-end notification. |
| `TimerView.swift`, `SettingsView.swift` | SwiftUI menu bar window and settings. |

Swift 6, SwiftUI, Swift Testing, no third-party dependencies. CI runs the test suite on every push.

## Roadmap

- Turn on a macOS Focus mode while a focus round runs.
- A weekly report of focus rounds with Swift Charts.
- Homebrew cask and automatic updates.

## License

[MIT](LICENSE)
