import Foundation
import SwiftData

enum StudentNoteCategory: String, CaseIterable, Identifiable, Codable {
    case academicProgress = "Academic Progress"
    case participation = "Classroom Participation"
    case behaviour = "Behaviour"
    case improvement = "Improvement"
    case general = "General Observation"

    var id: String { rawValue }
}

@Model
final class StudentNote {
    @Attribute(.unique) var id: UUID
    var title: String
    var description: String
    var category: String
    var createdAt: Date
    var student: Student?

    init(
        id: UUID = UUID(),
        student: Student,
        title: String,
        description: String,
        category: StudentNoteCategory,
        createdAt: Date = .now
    ) {
        self.id = id
        self.student = student
        self.title = title
        self.description = description
        self.category = category.rawValue
        self.createdAt = createdAt
    }
}
