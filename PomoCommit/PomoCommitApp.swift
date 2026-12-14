import SwiftUI
import UserNotifications

@main
struct PomoCommitApp: App {
    private let timer: PomodoroTimer
    private let notificationDelegate = NotificationDelegate()

    init() {
        let timer = PomodoroTimer()
        self.timer = timer
        UNUserNotificationCenter.current().delegate = notificationDelegate
        Notifier.requestPermission()
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            MainActor.assumeIsolated { timer.tick() }
        }
    }

    var body: some Scene {
        MenuBarExtra {
            TimerView(timer: timer)
        } label: {
            HStack {
                Image(systemName: timer.phase == .focus ? "brain.head.profile" : "cup.and.saucer")
                Text(PomodoroTimer.format(timer.remaining)).monospacedDigit()
            }
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView(timer: timer)
        }
    }
}
