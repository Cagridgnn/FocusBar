import SwiftUI

@main
struct PomoCommitApp: App {
    private let timer: PomodoroTimer

    init() {
        let timer = PomodoroTimer()
        self.timer = timer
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
    }
}
