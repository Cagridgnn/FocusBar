import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @Bindable var timer: PomodoroTimer
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginError: String?

    var body: some View {
        Form {
            Section("Süreler") {
                minutes("Odak", $timer.focusDuration)
                minutes("Kısa mola", $timer.shortBreakDuration)
                minutes("Uzun mola", $timer.longBreakDuration)
                Toggle("Sonraki fazı otomatik başlat", isOn: $timer.autoStartNext)
            }
            Section {
                Toggle("Oturum açılışında başlat", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, enabled in setLaunchAtLogin(enabled) }
                if let loginError {
                    Text(loginError).font(.caption).foregroundStyle(.red)
                }
            }
        }
        .formStyle(.columns)
    }

    private func minutes(_ title: String, _ seconds: Binding<TimeInterval>) -> some View {
        let value = Binding<Int>(
            get: { Int(seconds.wrappedValue / 60) },
            set: { seconds.wrappedValue = TimeInterval(min(max($0, 1), 120) * 60) }
        )
        return LabeledContent(title) {
            HStack(spacing: 6) {
                TextField(title, value: value, format: .number)
                    .labelsHidden()
                    .multilineTextAlignment(.trailing)
                    .frame(width: 48)
                Text("dk").foregroundStyle(.secondary)
                Stepper(title, value: value, in: 1...120).labelsHidden()
            }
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
