import SwiftUI
import UserNotifications

@main
struct FocusBarApp: App {
    /// Kestirmeler (App Intents) de aynı zamanlayıcıya erişsin diye paylaşılan örnek.
    static let timer = PomodoroTimer()
    private let notificationDelegate = NotificationDelegate()
    private let effects = TimerEffects()
    private var timer: PomodoroTimer { Self.timer }

    init() {
        let timer = Self.timer
        UNUserNotificationCenter.current().delegate = notificationDelegate
        Notifier.requestPermission()
        effects.onEndDateChange = { end, phase in
            if let end { Notifier.schedule(at: end, phase: phase) } else { Notifier.cancel() }
        }
        registerToggleHotKey {
            if timer.isRunning {
                timer.pause()
                HUD.show(symbol: "pause.fill", text: "Duraklatıldı · \(PomodoroTimer.format(timer.remaining))")
            } else {
                timer.start()
                HUD.show(symbol: "play.fill", text: "Başladı · \(PomodoroTimer.format(timer.remaining))")
            }
        }
        let effects = effects
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            MainActor.assumeIsolated {
                timer.tick()
                effects.sync(timer)
            }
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
