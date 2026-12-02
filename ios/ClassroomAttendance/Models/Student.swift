import Foundation
import SwiftData

@Model
final class Student {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var rollID: String
    var fullName: String
    var subjectGroup: String
    var enrollmentDate: Date
    var academicNotes: String
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \AttendanceRecord.student)
    var attendanceRecords: [AttendanceRecord] = []

    @Relationship(deleteRule: .cascade, inverse: \StudentNote.student)
    var notes: [StudentNote] = []

    @Relationship(deleteRule: .cascade, inverse: \Certificate.student)
    var certificates: [Certificate] = []

    init(
        id: UUID = UUID(),
        fullName: String,
        rollID: String,
        subjectGroup: String,
        enrollmentDate: Date = .now,
        academicNotes: String = "",
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.fullName = fullName
        self.rollID = rollID
        self.subjectGroup = subjectGroup
        self.enrollmentDate = enrollmentDate
        self.academicNotes = academicNotes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
