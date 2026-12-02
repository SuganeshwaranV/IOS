import Observation

@MainActor
@Observable
final class AuthenticationViewModel {
    private(set) var isAuthenticated = false
    private(set) var isAuthenticating = false
    var errorMessage: String?
    private(set) var successMessage: String?

    private let authenticationService = AuthenticationService()
    private let biometricService = BiometricAuthenticationService()

    var biometricAvailability: BiometricAvailability {
        biometricService.availability
    }

    func login(username: String, password: String) async {
        guard !isAuthenticating else { return }
        isAuthenticating = true
        errorMessage = nil
        successMessage = nil
        defer { isAuthenticating = false }

        await Task.yield()
        do {
            try authenticationService.authenticate(username: username, password: password)
            isAuthenticated = true
            successMessage = "You are signed in."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loginWithBiometrics() async {
        guard !isAuthenticating else { return }
        guard BiometricAuthenticationService.preferenceIsEnabled() else {
            errorMessage = BiometricAuthenticationError.disabled.localizedDescription
            return
        }
        guard biometricAvailability.isAvailable else {
            errorMessage = biometricAvailability.unavailableMessage
                ?? BiometricAuthenticationError.unavailable.localizedDescription
            return
        }
        isAuthenticating = true
        errorMessage = nil
        successMessage = nil
        defer { isAuthenticating = false }
        do {
            try await biometricService.authenticate()
            isAuthenticated = true
            successMessage = "You are signed in."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func logout() {
        isAuthenticated = false
        errorMessage = nil
        successMessage = nil
    }

    func clearSuccessMessage() {
        successMessage = nil
    }
}
