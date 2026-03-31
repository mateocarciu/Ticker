import AppKit
import Foundation

final class HapticEngine {
    private var lastPulseDate: Date = .distantPast
    private let performer = NSHapticFeedbackManager.defaultPerformer
    private var emissionAccumulator: Double = 0

    func pulse(hardness: HapticHardness, presence: Double) {
        let clampedPresence = min(max(presence, 0.02), 1.0)

        emissionAccumulator += clampedPresence
        if emissionAccumulator < 1.0 {
            return
        }
        emissionAccumulator -= 1.0

        let now = Date()
        let spacing = hardness.minimumSpacingSeconds + (1.0 - clampedPresence) * 0.14
        guard now.timeIntervalSince(lastPulseDate) >= spacing else {
            return
        }

        let pattern: NSHapticFeedbackManager.FeedbackPattern
        if clampedPresence < 0.7 {
            pattern = .levelChange
        } else if hardness == .heavy {
            pattern = .alignment
        } else {
            pattern = .levelChange
        }

        let scaledPulses = Int(round(Double(hardness.pulseCount) * (0.45 + 0.55 * clampedPresence)))
        let pulseCount = max(1, scaledPulses)

        for _ in 0..<pulseCount {
            performer.perform(pattern, performanceTime: .now)
        }
        lastPulseDate = now
    }
}
