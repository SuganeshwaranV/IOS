import Foundation

enum AuthenticationError: Error, Equatable, LocalizedError {
    case emptyUsername
    case emptyPassword
    case invalidCredentials

    var errorDescription: String? {
        switch self {
        case .emptyUsername:
            return "Enter your educator username."
        case .emptyPassword:
            return "Enter your password."
        case .invalidCredentials:
            return "The username or password is incorrect."
        }
    }
}

struct AuthenticationService {
    func authenticate(username: String, password: String) throws {
        let cleanedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedUsername.isEmpty else { throw AuthenticationError.emptyUsername }
        guard !password.isEmpty else { throw AuthenticationError.emptyPassword }
        guard cleanedUsername.localizedCaseInsensitiveCompare(AppConfiguration.demoUsername) == .orderedSame,
              password == AppConfiguration.demoPassword else {
            throw AuthenticationError.invalidCredentials
        }
    }
}
