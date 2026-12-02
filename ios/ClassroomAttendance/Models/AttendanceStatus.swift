import Foundation

enum AttendanceStatus: String, CaseIterable, Identifiable, Codable {
    case present = "Present"
    case absent = "Absent"
    case late = "Late"

    var id: String { rawValue }
}
