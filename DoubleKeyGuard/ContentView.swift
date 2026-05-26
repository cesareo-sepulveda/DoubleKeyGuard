import SwiftUI

struct ContentView: View {
    @ObservedObject var keyboardGuard: KeyboardDebounceGuard
    @EnvironmentObject private var loginLaunchManager: LoginLaunchManager

    var onSettingsChanged: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("DoubleKeyGuard")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Filters accidental repeated key presses caused by keyboard bounce.")
                .foregroundStyle(.secondary)

            Toggle("Filter enabled", isOn: Binding(
                get: { keyboardGuard.enabled },
                set: { newValue in
                    keyboardGuard.enabled = newValue
                    onSettingsChanged()
                }
            ))

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Threshold")
                    Spacer()
                    Text("\(Int(keyboardGuard.thresholdMs)) ms")
                        .monospacedDigit()
                }

                Slider(
                    value: Binding(
                        get: { keyboardGuard.thresholdMs },
                        set: { newValue in
                            keyboardGuard.thresholdMs = newValue
                            onSettingsChanged()
                        }
                    ),
                    in: 20...300,
                    step: 5
                )

                Text("Recommended: 45-80 ms. Try higher values only if duplicates continue.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text(keyboardGuard.status)
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 8) {
                Toggle("Launch at login", isOn: Binding(
                    get: { loginLaunchManager.isEnabled },
                    set: { newValue in
                        loginLaunchManager.setEnabled(newValue)
                        onSettingsChanged()
                    }
                ))

                Text(loginLaunchManager.statusMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack {
                Button("Restart Filter") {
                    keyboardGuard.restart()
                    onSettingsChanged()
                }

                Button("Open Privacy Settings") {
                    keyboardGuard.openPrivacySettings()
                }
            }
        }
        .padding(24)
        .frame(width: 430)
    }
}
