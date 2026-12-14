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
                    if timer.isRunning { timer.pause() } else { timer.start() }
                }
                .keyboardShortcut(.defaultAction)
                Button("Sıfırla") { timer.reset() }
                Button("Atla") { timer.skip() }
            }
            Text("Bugün: \(timer.focusCount(on: timer.now)) tur · Bu hafta: \(timer.weekFocusCount(containing: timer.now)) tur")
                .font(.caption)
                .foregroundStyle(.secondary)
            Divider()
            HStack {
                // LSUIElement uygulamada ayar penceresi arkada açılabiliyor; önce öne al.
                SettingsLink { Text("Ayarlar…") }
                    .simultaneousGesture(TapGesture().onEnded { NSApp.activate() })
                Button("Çıkış") { NSApplication.shared.terminate(nil) }
            }
        }
        .padding()
        .frame(width: 240)
    }
}
