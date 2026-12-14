import Charts
import SwiftUI

struct TimerView: View {
    let timer: PomodoroTimer
    let github: GitHubService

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
                    if timer.isRunning {
                        timer.pause()
                        Notifier.cancel()
                    } else {
                        timer.start()
                        if let end = timer.endDate { Notifier.schedule(at: end, phase: timer.phase) }
                    }
                }
                .keyboardShortcut(.defaultAction)
                Button("Sıfırla") { timer.reset(); Notifier.cancel() }
                Button("Atla") { timer.skip(); Notifier.cancel() }
            }
            Text("Bugün: \(timer.focusCount(on: timer.now)) tur · Bu hafta: \(timer.weekFocusCount(containing: timer.now)) tur")
                .font(.caption)
                .foregroundStyle(.secondary)
            Divider()
            githubSection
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
        .task { await github.refresh() }
    }

    @ViewBuilder private var githubSection: some View {
        let today = PomodoroTimer.dayKey(timer.now)
        VStack(spacing: 4) {
            Text("GitHub").font(.subheadline.bold())
            if let stats = github.stats {
                Text("Bugün: \(stats.count(on: today)) katkı · Seri: \(stats.streak(today: today)) gün")
                    .font(.caption)
                Chart(stats.lastSevenDays(today: today), id: \.date) { day in
                    BarMark(
                        x: .value("Gün", String(day.date.suffix(2))),  // ayın günü: "08"…"14"
                        y: .value("Katkı", day.count)
                    )
                    .foregroundStyle(day.date == today ? Color.accentColor : Color.green)
                }
                .chartYAxis(.hidden)
                .frame(height: 60)
                .accessibilityLabel("Son 7 günün katkı grafiği")
            }
            if let error = github.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }
}
