import Foundation

final class ProfileStore {
    private enum Constants {
        static let defaultsKey = "ticker.profile.global"
    }

    func loadProfile() -> AppProfile {
        guard
            let data = UserDefaults.standard.data(forKey: Constants.defaultsKey),
            let decoded = try? JSONDecoder().decode(AppProfile.self, from: data)
        else {
            return Self.defaultProfile()
        }
        return decoded
    }

    func saveProfile(_ profile: AppProfile) {
        guard let encoded = try? JSONEncoder().encode(profile) else {
            return
        }
        UserDefaults.standard.set(encoded, forKey: Constants.defaultsKey)
    }

    static func defaultProfile() -> AppProfile {
        AppProfile(
            thresholdPixels: 28,
            hardness: .medium,
            includeMomentum: false,
            notchPresence: 0.6
        )
    }
}
