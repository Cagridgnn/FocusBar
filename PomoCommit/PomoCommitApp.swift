import SwiftUI
import UserNotifications

@main
struct PomoCommitApp: App {
    private let timer: PomodoroTimer
    private let github: GitHubService
    private let notificationDelegate = NotificationDelegate()

    init() {
        let timer = PomodoroTimer()
        let github = GitHubService()
        self.timer = timer
        self.github = github
        UNUserNotificationCenter.current().delegate = notificationDelegate
        Notifier.requestPermission()
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            MainActor.assumeIsolated { timer.tick() }
        }
        // GitHub verisi 30 dakikada bir; pencere açılınca da TimerView yeniler.
        Timer.scheduledTimer(withTimeInterval: 30 * 60, repeats: true) { _ in
            Task { @MainActor in await github.refresh() }
        }
    }

    var body: some Scene {
        MenuBarExtra {
            TimerView(timer: timer, github: github)
        } label: {
            HStack {
                Image(systemName: timer.phase == .focus ? "brain.head.profile" : "cup.and.saucer")
                Text(PomodoroTimer.format(timer.remaining)).monospacedDigit()
            }
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView(timer: timer, github: github)
        }
    }
}
