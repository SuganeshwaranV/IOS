import Foundation

enum AppConfiguration {
    static let name = "Classroom Attendance"
    static let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    static let demoUsername = "educator"
    static let demoPassword = "classroom123"
}
