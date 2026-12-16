import Charts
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

    /// Odak ikonla aynı turuncu; mola sakin bir yeşil.
    private var tint: Color {
        timer.phase == .focus ? Color(red: 0.93, green: 0.35, blue: 0.29) : .green
    }

    private var progress: Double {
        let total = timer.duration(of: timer.phase)
        return total > 0 ? 1 - timer.remaining / total : 0
    }

    @State private var showingSettings = false

    var body: some View {
        Group {
            if showingSettings {
                VStack(alignment: .leading, spacing: 8) {
                    Button { showingSettings = false } label: { Label("Geri", systemImage: "chevron.left") }
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                        .font(.callout)
                    SettingsView(timer: timer)
                }
            } else {
                main
            }
        }
        .padding(16)
        .frame(width: 260)
    }

    private var main: some View {
        VStack(spacing: 14) {
            ring
            cycleDots
            controls
            stats
            Divider()
            HStack {
                Button { showingSettings = true } label: { Label("Ayarlar", systemImage: "gearshape") }
                Spacer()
                Button { NSApplication.shared.terminate(nil) } label: { Label("Çıkış", systemImage: "power") }
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
            .font(.callout)
        }
    }

    private var ring: some View {
        ZStack {
            // Nötr iz: menünün cam arka planı ne renk olursa olsun görünür.
            Circle().stroke(Color.primary.opacity(0.12), lineWidth: 10)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(tint, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: progress)
            VStack(spacing: 2) {
                Text(PomodoroTimer.format(timer.remaining))
                    .font(.system(size: 38, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                Text(phaseName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(tint, in: Capsule())
            }
        }
        .frame(width: 170, height: 170)
    }

    /// Uzun molaya kadar kaç odak turu kaldığını gösterir.
    private var cycleDots: some View {
        let done = timer.completedFocuses % timer.focusesPerLongBreak
        return HStack(spacing: 6) {
            ForEach(0..<timer.focusesPerLongBreak, id: \.self) { i in
                Circle()
                    .fill(i < done ? tint : Color.secondary.opacity(0.25))
                    .frame(width: 7, height: 7)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Uzun molaya \(timer.focusesPerLongBreak - done) tur")
    }

    private var controls: some View {
        HStack(spacing: 22) {
            iconButton("arrow.counterclockwise", "Sıfırla") { timer.reset() }
            Button {
                if timer.isRunning { timer.pause() } else { timer.start() }
            } label: {
                Image(systemName: timer.isRunning ? "pause.fill" : "play.fill")
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(tint, in: Circle())
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.defaultAction)
            .accessibilityLabel(timer.isRunning ? "Duraklat" : "Başlat")
            .help("Başlat/Duraklat (her yerden ⌃⌥P)")
            iconButton("forward.end.fill", "Atla") { timer.skip() }
        }
    }

    private func iconButton(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.title3).frame(width: 32, height: 32)
                .contentShape(Rectangle())  // .plain stilde boş alan da tıklansın
        }
        .buttonStyle(.plain)
        .foregroundStyle(.secondary)
        .help(label)
        .accessibilityLabel(label)
    }

    private var stats: some View {
        let days = timer.recentDays(7, endingAt: timer.now)
        let total = days.reduce(0) { $0 + $1.count }
        return VStack(spacing: 6) {
            Chart(days, id: \.date) { day in
                BarMark(x: .value("Gün", day.date, unit: .day), y: .value("Tur", day.count))
                    .foregroundStyle(Calendar.current.isDate(day.date, inSameDayAs: timer.now) ? tint : tint.opacity(0.4))
                    .cornerRadius(3)
            }
            .chartYScale(domain: 0...max(4, days.map(\.count).max() ?? 0))
            .chartYAxis(.hidden)
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) {
                    AxisValueLabel(format: .dateTime.weekday(.abbreviated), centered: true)
                }
            }
            .frame(height: 64)
            .accessibilityLabel("Son 7 günün odak turları")
            HStack(spacing: 16) {
                Label("Bugün \(timer.focusCount(on: timer.now))", systemImage: "flame.fill")
                Label("Son 7 gün \(total)", systemImage: "calendar")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }
}
