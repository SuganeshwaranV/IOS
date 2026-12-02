import Foundation
import Observation

@Observable
final class SettingsViewModel {
    static let educatorNamePreferenceKey = "classroomAttendance.educatorName"

    private let defaults: UserDefaults

    private(set) var educatorName: String
    private(set) var biometricAvailability: BiometricAvailability
    private(set) var biometricPreference: Bool
    private(set) var profileErrorMessage: String?

    var username: String { AppConfiguration.demoUsername }
    var role: String { "Educator" }
    var biometricLoginEnabled: Bool {
        biometricPreference && biometricAvailability.isAvailable
    }

    init(
        defaults: UserDefaults = .standard,
        biometricAvailability: BiometricAvailability? = nil
    ) {
        self.defaults = defaults
        educatorName = defaults.string(forKey: Self.educatorNamePreferenceKey) ?? "Classroom educator"
        self.biometricAvailability = biometricAvailability ?? BiometricAuthenticationService().availability
        biometricPreference = BiometricAuthenticationService.preferenceIsEnabled(defaults: defaults)
    }

    @discardableResult
    func updateEducatorName(_ name: String) -> Bool {
        let cleanedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedName.isEmpty else {
            profileErrorMessage = "Enter an educator name."
            return false
        }

        educatorName = cleanedName
        defaults.set(cleanedName, forKey: Self.educatorNamePreferenceKey)
        profileErrorMessage = nil
        return true
    }

    @discardableResult
    func setBiometricLoginEnabled(_ enabled: Bool) -> Bool {
        guard !enabled || biometricAvailability.isAvailable else {
            biometricPreference = false
            defaults.set(false, forKey: BiometricAuthenticationService.preferenceKey)
            return false
        }

        biometricPreference = enabled
        defaults.set(enabled, forKey: BiometricAuthenticationService.preferenceKey)
        return true
    }

    func clearProfileError() {
        profileErrorMessage = nil
    }
}
