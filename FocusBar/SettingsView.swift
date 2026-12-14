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
                Toggle("Süre bitince sonraki fazı otomatik başlat", isOn: $timer.autoStartNext)
            }
            Section {
                Toggle("Oturum açılışında başlat", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, enabled in setLaunchAtLogin(enabled) }
                if let loginError {
                    Text(loginError).font(.caption).foregroundStyle(.red)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 360)
    }

    private func minutes(_ title: String, _ seconds: Binding<TimeInterval>) -> some View {
        Stepper(
            "\(title): \(Int(seconds.wrappedValue / 60)) dk",
            value: Binding(get: { seconds.wrappedValue / 60 }, set: { seconds.wrappedValue = $0 * 60 }),
            in: 1...120
        )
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
