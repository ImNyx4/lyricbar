import SwiftUI
import ServiceManagement

struct SettingsView: View {
    @AppStorage("lyricLineCount") private var lineCount: Int = 5
    @AppStorage("lyricFontSize") private var fontSize: Double = 16
    @AppStorage("overlayOpacity") private var overlayOpacity: Double = 1.0
    @AppStorage("launchAtLogin") private var launchAtLogin: Bool = false

    var body: some View {
        Form {
            Section("Display") {
                Stepper("Lyric lines: \(lineCount)", value: $lineCount, in: 3...9, step: 2)
                HStack {
                    Text("Font size: \(Int(fontSize))")
                    Slider(value: $fontSize, in: 12...24, step: 1)
                }
                HStack {
                    Text("Opacity: \(Int(overlayOpacity * 100))%")
                    Slider(value: $overlayOpacity, in: 0.3...1.0, step: 0.05)
                }
            }

            Section("General") {
                Toggle("Launch at login", isOn: Binding(
                    get: { launchAtLogin },
                    set: { newValue in
                        launchAtLogin = newValue
                        updateLaunchAtLogin(newValue)
                    }
                ))
            }

            Section {
                HStack {
                    Text("LyricBar v\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")")
                        .foregroundStyle(.secondary)
                    Spacer()
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 320, height: 280)
    }

    private func updateLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            print("Launch at login error: \(error)")
        }
    }
}
