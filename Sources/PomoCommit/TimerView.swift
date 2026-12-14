import SwiftUI

struct TimerView: View {
    let timer: PomodoroTimer

    private var phaseName: String {
        switch timer.phase {
        case .focus: "Odak"
        case .shortBreak: "Kısa mola"
        case .longBreak: "Uzun mola"
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            Text(phaseName).font(.headline)
            Text(PomodoroTimer.format(timer.remaining))
                .font(.system(size: 40, weight: .medium, design: .rounded))
                .monospacedDigit()
            HStack {
                Button(timer.isRunning ? "Duraklat" : "Başlat") {
                    timer.isRunning ? timer.pause() : timer.start()
                }
                .keyboardShortcut(.defaultAction)
                Button("Sıfırla") { timer.reset() }
                Button("Atla") { timer.skip() }
            }
            Text("Tamamlanan odak: \(timer.completedFocuses)")
                .font(.caption)
                .foregroundStyle(.secondary)
            Divider()
            Button("Çıkış") { NSApplication.shared.terminate(nil) }
        }
        .padding()
        .frame(width: 240)
    }
}
