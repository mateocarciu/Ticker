import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showAdvanced = false

    var body: some View {
        ZStack {
            Color(NSColor.controlBackgroundColor).ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 0) {
                headerSection
                    .padding(24)
                    .padding(.bottom, 8)

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        if !appState.hasAccessibilityPermission {
                            permissionBanner
                        }

                        statusCard

                        presetsSection

                        if showAdvanced {
                            advancedSection
                        }

                        Spacer(minLength: 20)
                    }
                    .padding(24)
                }
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Ticker")
                    .font(.system(size: 32, weight: .bold, design: .default))
                Text("Haptic Scroll Wheel")
                    .font(.system(size: 13, weight: .regular, design: .default))
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var permissionBanner: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "exclamationmark.circle.fill")
                    .foregroundStyle(.orange)
                    .font(.title3)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Permission Required")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Accessibility access needed for scroll detection")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
            }
            HStack(spacing: 10) {
                Button(action: {
                    if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                        NSWorkspace.shared.open(url)
                    }
                }) {
                    Text("Open Settings")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                Button(action: {
                    appState.refreshPermissionsAndRestartIfNeeded()
                }) {
                    Text("Retry")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(14)
        .background(Color.orange.opacity(0.08))
        .cornerRadius(12)
        .border(Color.orange.opacity(0.2), width: 1)
    }

    private var statusCard: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(statusColor)
                .frame(width: 12, height: 12)
            VStack(alignment: .leading, spacing: 2) {
                Text("Status")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text(statusText)
                    .font(.system(size: 14, weight: .medium))
            }
            Spacer()
            Toggle(
                "",
                isOn: Binding(
                    get: { appState.isEnabled },
                    set: { appState.setEnabled($0) }
                )
            )
            .toggleStyle(.switch)
        }
        .padding(14)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(10)
    }

    private var presetsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Quick Presets")
                        .font(.system(size: 16, weight: .semibold))
                    Text("Tap to apply profile")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if showAdvanced {
                    Button(
                        action: { withAnimation { showAdvanced = false } }
                    ) {
                        Text("Hide")
                            .font(.caption2)
                            .foregroundStyle(.blue)
                    }
                } else {
                    Button(
                        action: { withAnimation { showAdvanced = true } }
                    ) {
                        Text("Advanced")
                            .font(.caption2)
                            .foregroundStyle(.blue)
                    }
                }
            }

            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    presetButton(.ultraLight)
                    presetButton(.light)
                }
                HStack(spacing: 8) {
                    presetButton(.medium)
                    presetButton(.heavy)
                }
            }
        }
    }

    private func presetButton(_ preset: HapticPreset) -> some View {
        let isActive = abs(preset.config.presence - appState.profile.notchPresence) < 0.01

        return Button(action: { appState.applyPreset(preset) }) {
            VStack(alignment: .center, spacing: 8) {
                Image(systemName: presetIcon(preset))
                    .font(.system(size: 20, weight: .semibold))
                
                VStack(alignment: .center, spacing: 2) {
                    Text(preset.label)
                        .font(.system(size: 13, weight: .semibold))
                    Text("\(Int(preset.config.presence * 100))%")
                        .font(.system(size: 11, weight: .regular, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 90)
            .background(
                isActive
                    ? Color.blue.opacity(0.15)
                    : Color.gray.opacity(0.08)
            )
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isActive ? Color.blue.opacity(0.5) : Color.clear,
                        lineWidth: 2
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private func presetIcon(_ preset: HapticPreset) -> String {
        switch preset {
        case .ultraLight:
            return "moon.stars"
        case .light:
            return "cloud.drizzle"
        case .medium:
            return "wave.3.right"
        case .heavy:
            return "bolt.fill"
        }
    }

    private var advancedSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Divider()

            VStack(alignment: .leading, spacing: 12) {
                Text("Fine Tune")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.secondary)

                // Step Threshold
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Label("Step Threshold", systemImage: "ruler.fill")
                            .font(.system(size: 13, weight: .semibold))
                        Spacer()
                        Text("\(Int(appState.profile.thresholdPixels)) px")
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .foregroundStyle(.blue)
                    }
                    Slider(
                        value: Binding(
                            get: { appState.profile.thresholdPixels },
                            set: { newValue in
                                appState.updateProfile { profile in
                                    profile.thresholdPixels = min(max(newValue, 5), 120)
                                }
                            }
                        ),
                        in: 5...120,
                        step: 1
                    )
                }

                // Notch Presence
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Label("Notch Presence", systemImage: "waveform")
                            .font(.system(size: 13, weight: .semibold))
                        Spacer()
                        Text("\(Int(appState.profile.notchPresence * 100))%")
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .foregroundStyle(.blue)
                    }
                    Slider(
                        value: Binding(
                            get: { appState.profile.notchPresence },
                            set: { newValue in
                                appState.updateProfile { profile in
                                    profile.notchPresence = min(max(newValue, 0.02), 1.0)
                                }
                            }
                        ),
                        in: 0.02...1.0,
                        step: 0.01
                    )
                }

                // Hardness
                VStack(alignment: .leading, spacing: 8) {
                    Label("Hardness", systemImage: "bolt.fill")
                        .font(.system(size: 13, weight: .semibold))
                    Picker(
                        "Hardness",
                        selection: Binding(
                            get: { appState.profile.hardness },
                            set: { newValue in
                                appState.updateProfile { profile in
                                    profile.hardness = newValue
                                }
                            }
                        )
                    ) {
                        ForEach(HapticHardness.allCases) { hardness in
                            Text(hardness.label).tag(hardness)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // Momentum
                Toggle(
                    isOn: Binding(
                        get: { appState.profile.includeMomentum },
                        set: { newValue in
                            appState.updateProfile { profile in
                                profile.includeMomentum = newValue
                            }
                        }
                    )
                ) {
                    Label("Include momentum notches", systemImage: "arrow.up.right")
                        .font(.system(size: 13, weight: .semibold))
                }
            }
            .padding(12)
            .background(Color.gray.opacity(0.05))
            .cornerRadius(10)
        }
    }

    private var statusText: String {
        if !appState.isEnabled {
            return "Paused"
        }

        if !appState.hasAccessibilityPermission {
            return "Waiting for permission"
        }

        return "Running"
    }

    private var statusColor: Color {
        if !appState.isEnabled {
            return .gray
        }

        if !appState.hasAccessibilityPermission {
            return .orange
        }

        return .green
    }
}
