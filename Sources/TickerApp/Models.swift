import Foundation

struct AppProfile: Codable, Equatable {
    var thresholdPixels: Double
    var hardness: HapticHardness
    var includeMomentum: Bool
    var notchPresence: Double
}

enum HapticHardness: String, CaseIterable, Codable, Identifiable {
    case light
    case medium
    case heavy

    var id: String { rawValue }

    var label: String {
        switch self {
        case .light:
            return "Light"
        case .medium:
            return "Medium"
        case .heavy:
            return "Heavy"
        }
    }

    var pulseCount: Int {
        switch self {
        case .light:
            return 1
        case .medium:
            return 1
        case .heavy:
            return 2
        }
    }

    var minimumSpacingSeconds: Double {
        switch self {
        case .light:
            return 0.06
        case .medium:
            return 0.045
        case .heavy:
            return 0.032
        }
    }
}

enum HapticPreset: String, CaseIterable, Identifiable {
    case ultraLight
    case light
    case medium
    case heavy

    var id: String { rawValue }

    var label: String {
        switch self {
        case .ultraLight:
            return "Ultra Light"
        case .light:
            return "Light"
        case .medium:
            return "Medium"
        case .heavy:
            return "Heavy"
        }
    }

    var config: (threshold: Double, hardness: HapticHardness, presence: Double) {
        switch self {
        case .ultraLight:
            return (threshold: 50, hardness: .light, presence: 0.12)
        case .light:
            return (threshold: 35, hardness: .light, presence: 0.28)
        case .medium:
            return (threshold: 28, hardness: .medium, presence: 0.6)
        case .heavy:
            return (threshold: 18, hardness: .heavy, presence: 0.85)
        }
    }
}

enum MomentumMode: String, CaseIterable, Codable, Identifiable {
    case include
    case fingerOnly

    var id: String { rawValue }
}
