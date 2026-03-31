import ApplicationServices
import AppKit
import Foundation

@MainActor
final class AppState: ObservableObject {
    @Published var hasAccessibilityPermission: Bool = false
    @Published var isEnabled: Bool = true
    @Published var profile: AppProfile = ProfileStore.defaultProfile()

    private let profileStore = ProfileStore()
    private let hapticEngine = HapticEngine()
    private var scrollInterceptor: ScrollInterceptor?

    private var scrollAccumulatorPixels: Double = 0

    private enum DefaultsKeys {
        static let isEnabled = "ticker.service.enabled"
    }

    init() {
        profile = profileStore.loadProfile()
        if UserDefaults.standard.object(forKey: DefaultsKeys.isEnabled) != nil {
            isEnabled = UserDefaults.standard.bool(forKey: DefaultsKeys.isEnabled)
        }
    }

    func start() {
        requestAccessibilityPermissionIfNeeded()
        updatePermissionState()
        updateRuntimeState()
    }

    func refreshPermissionsAndRestartIfNeeded() {
        updatePermissionState()
        updateRuntimeState()
    }

    func setEnabled(_ enabled: Bool) {
        isEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: DefaultsKeys.isEnabled)

        if !enabled {
            scrollAccumulatorPixels = 0
        }

        updateRuntimeState()
    }

    func updateProfile(_ updater: (inout AppProfile) -> Void) {
        updater(&profile)
        profileStore.saveProfile(profile)
    }

    func applyPreset(_ preset: HapticPreset) {
        let config = preset.config
        updateProfile { profile in
            profile.thresholdPixels = config.threshold
            profile.hardness = config.hardness
            profile.notchPresence = config.presence
        }
    }



    private func startScrollInterceptor() {
        scrollInterceptor = ScrollInterceptor(
            eventHandler: { [weak self] eventContext in
                guard let self else { return }
                Task { @MainActor in
                    self.consumeScrollEvent(eventContext)
                }
            },
            stateHandler: { [weak self] eventType in
                guard let self else { return }
                Task { @MainActor in
                    self.handleTapStateEvent(eventType)
                }
            }
        )
        scrollInterceptor?.start()
    }

    private func stopScrollInterceptor() {
        scrollInterceptor?.stop()
        scrollInterceptor = nil
    }

    private func consumeScrollEvent(_ event: ScrollEventContext) {
        guard profile.thresholdPixels > 0 else { return }

        if !profile.includeMomentum && event.isMomentum {
            return
        }

        scrollAccumulatorPixels += abs(event.pixelDeltaY)

        let threshold = profile.thresholdPixels
        while scrollAccumulatorPixels >= threshold {
            hapticEngine.pulse(hardness: profile.hardness, presence: profile.notchPresence)
            scrollAccumulatorPixels -= threshold
        }
    }

    private func requestAccessibilityPermissionIfNeeded() {
        let options = [kAXTrustedCheckOptionPrompt.takeRetainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    private func updatePermissionState() {
        hasAccessibilityPermission = AXIsProcessTrusted()
    }

    private func updateRuntimeState() {
        if isEnabled && hasAccessibilityPermission {
            if scrollInterceptor == nil {
                startScrollInterceptor()
            }
            return
        }

        stopScrollInterceptor()
    }

    private func handleTapStateEvent(_ eventType: CGEventType) {
        if eventType == .tapDisabledByUserInput || eventType == .tapDisabledByTimeout {
            updatePermissionState()
            updateRuntimeState()
        }
    }
}
