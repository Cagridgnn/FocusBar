import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @Bindable var timer: PomodoroTimer
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginError: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Süreler").font(.headline)
            minutes("Odak", $timer.focusDuration)
            minutes("Kısa mola", $timer.shortBreakDuration)
            minutes("Uzun mola", $timer.longBreakDuration)
            Divider()
            toggle("Sonraki fazı otomatik başlat", $timer.autoStartNext)
            toggle("Oturum açılışında başlat", $launchAtLogin)
                .onChange(of: launchAtLogin) { _, enabled in setLaunchAtLogin(enabled) }
            if let loginError {
                Text(loginError).font(.caption).foregroundStyle(.red)
            }
        }
    }

    private func toggle(_ title: String, _ isOn: Binding<Bool>) -> some View {
        HStack {
            Text(title)
            Spacer()
            Toggle(title, isOn: isOn).labelsHidden().toggleStyle(.switch).controlSize(.small)
        }
    }

    private func minutes(_ title: String, _ seconds: Binding<TimeInterval>) -> some View {
        let value = Binding<Int>(
            get: { Int(seconds.wrappedValue / 60) },
            set: { seconds.wrappedValue = TimeInterval(min(max($0, 1), 120) * 60) }
        )
        return HStack(spacing: 6) {
            Text(title)
            Spacer()
            TextField(title, value: value, format: .number)
                .labelsHidden()
                .multilineTextAlignment(.trailing)
                .frame(width: 44)
            Text("dk").foregroundStyle(.secondary)
            Stepper(title, value: value, in: 1...120).labelsHidden()
        }
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            loginError = nil
        } catch {
            loginError = error.localizedDescription
        }
    }
}
