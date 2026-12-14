import SwiftUI

@main
struct PomoCommitApp: App {
    private let timer: PomodoroTimer

    init() {
        let timer = PomodoroTimer()
        self.timer = timer
        // shortcut: SwiftPM'de Info.plist yok; Xcode projesine geçince LSUIElement = true ile değiştir.
        NSApplication.shared.setActivationPolicy(.accessory)
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            MainActor.assumeIsolated { timer.tick() }
        }
    }

    var body: some Scene {
        MenuBarExtra {
            TimerView(timer: timer)
        } label: {
            let icon = timer.phase == .focus ? "brain.head.profile" : "cup.and.saucer"
            Text("\(Image(systemName: icon)) \(PomodoroTimer.format(timer.remaining))")
                .monospacedDigit()
        }
        .menuBarExtraStyle(.window)
    }
}
