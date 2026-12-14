import AppIntents

struct StartTimerIntent: AppIntent {
    static let title: LocalizedStringResource = "Pomodoro'yu başlat"

    @MainActor
    func perform() async throws -> some IntentResult {
        FocusBarApp.timer.start()
        return .result()
    }
}

struct PauseTimerIntent: AppIntent {
    static let title: LocalizedStringResource = "Pomodoro'yu duraklat"

    @MainActor
    func perform() async throws -> some IntentResult {
        FocusBarApp.timer.pause()
        return .result()
    }
}

struct FocusBarShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartTimerIntent(),
            phrases: ["\(.applicationName) başlat", "\(.applicationName) ile odaklan"],
            shortTitle: "Başlat",
            systemImageName: "play.fill"
        )
        AppShortcut(
            intent: PauseTimerIntent(),
            phrases: ["\(.applicationName) duraklat"],
            shortTitle: "Duraklat",
            systemImageName: "pause.fill"
        )
    }
}
