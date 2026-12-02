import Foundation
import SwiftData

@Model
final class AttendanceRecord {
    @Attribute(.unique) var id: UUID
    var date: Date
    var status: AttendanceStatus
    var remarks: String?
    var student: Student?

    init(
        id: UUID = UUID(),
        student: Student,
        date: Date,
        status: AttendanceStatus,
        remarks: String? = nil
    ) {
        self.id = id
        self.student = student
        self.date = Calendar.current.startOfDay(for: date)
        self.status = status
        self.remarks = remarks
    }
}
