import Foundation
import LocalAuthentication

struct BiometricAvailability: Equatable {
    let isAvailable: Bool
    let name: String
    let symbol: String
    let unavailableMessage: String?
}

struct BiometricAuthenticationService {
    static let preferenceKey = "classroomAttendance.biometricLoginEnabled"

    static func preferenceIsEnabled(defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: preferenceKey)
    }

    var availability: BiometricAvailability {
        let context = LAContext()
        var error: NSError?
        let isAvailable = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        let name: String
        let symbol: String
        switch context.biometryType {
        case .faceID:
            name = "Face ID"
            symbol = "faceid"
        case .touchID:
            name = "Touch ID"
            symbol = "touchid"
        case .none:
            name = "Biometrics"
            symbol = "lock.shield"
        @unknown default:
            name = "Biometrics"
            symbol = "lock.shield"
        }
        return BiometricAvailability(
            isAvailable: isAvailable,
            name: name,
            symbol: symbol,
            unavailableMessage: isAvailable ? nil : unavailableMessage(for: error)
        )
    }

    func authenticate() async throws {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            throw authenticationError(for: error)
        }
        do {
            let authenticated = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Sign in to view your classroom records."
            )
            guard authenticated else { throw BiometricAuthenticationError.failed }
        } catch {
            throw authenticationError(for: error)
        }
    }

    private func authenticationError(for error: Error?) -> BiometricAuthenticationError {
        guard let error else { return .unavailable }
        return authenticationError(for: error)
    }

    private func authenticationError(for error: Error) -> BiometricAuthenticationError {
        guard let error = error as? LAError else { return .failed }
        switch error.code {
        case .biometryNotEnrolled:
            return .notEnrolled
        case .biometryNotAvailable, .passcodeNotSet:
            return .unavailable
        case .biometryLockout:
            return .lockedOut
        case .userCancel, .appCancel, .systemCancel:
            return .cancelled
        case .userFallback:
            return .manualFallback
        case .authenticationFailed:
            return .failed
        default:
            return .failed
        }
    }

    private func unavailableMessage(for error: NSError?) -> String {
        guard let error = error as? LAError else {
            return "Biometric sign-in is unavailable. Use your password to sign in."
        }
        switch error.code {
        case .biometryNotEnrolled:
            return "Set up Face ID or Touch ID on this device, or sign in with your password."
        case .biometryLockout:
            return "Biometrics are locked. Unlock your device and use your password to sign in."
        case .biometryNotAvailable, .passcodeNotSet:
            return "Biometrics are unavailable on this device. Use your password to sign in."
        default:
            return "Biometric sign-in is unavailable. Use your password to sign in."
        }
    }
}

enum BiometricAuthenticationError: LocalizedError {
    case disabled
    case unavailable
    case notEnrolled
    case lockedOut
    case cancelled
    case manualFallback
    case failed

    var errorDescription: String? {
        switch self {
        case .disabled:
            return "Biometric sign-in is turned off. Use your educator username and password."
        case .unavailable:
            return "Biometric sign-in is unavailable. Use your educator password instead."
        case .notEnrolled:
            return "No Face ID or Touch ID is enrolled. Use your educator password instead."
        case .lockedOut:
            return "Biometrics are locked. Unlock your device or use your educator password."
        case .cancelled:
            return "Biometric sign-in was cancelled. You can try again or use your password."
        case .manualFallback:
            return "Use your educator username and password to sign in."
        case .failed:
            return "Biometric authentication was unsuccessful. Try again or use your password."
        }
    }
}
