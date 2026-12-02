import Foundation
import SwiftData

enum DataServiceError: Error, Equatable, LocalizedError {
    case missingStudentName
    case missingRollID
    case missingSubjectGroup
    case duplicateRollID(String)
    case missingNoteTitle
    case missingNoteDescription

    var errorDescription: String? {
        switch self {
        case .missingStudentName:
            return "Enter the student's full name."
        case .missingRollID:
            return "Enter a roll ID."
        case .missingSubjectGroup:
            return "Enter a class or subject group."
        case .duplicateRollID(let rollID):
            return "Roll ID \(rollID) is already in use."
        case .missingNoteTitle:
            return "Enter a note title."
        case .missingNoteDescription:
            return "Enter a note description."
        }
    }
}

@MainActor
enum DataService {
    @discardableResult
    static func saveStudent(
        _ existingStudent: Student? = nil,
        fullName: String,
        rollID: String,
        subjectGroup: String,
        enrollmentDate: Date,
        academicNotes: String,
        in context: ModelContext
    ) throws -> Student {
        let name = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        let identifier = rollID.trimmingCharacters(in: .whitespacesAndNewlines)
        let group = subjectGroup.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !name.isEmpty else { throw DataServiceError.missingStudentName }
        guard !identifier.isEmpty else { throw DataServiceError.missingRollID }
        guard !group.isEmpty else { throw DataServiceError.missingSubjectGroup }

        let students = try context.fetch(FetchDescriptor<Student>())
        let duplicateExists = students.contains {
            $0.id != existingStudent?.id
                && $0.rollID.localizedCaseInsensitiveCompare(identifier) == .orderedSame
        }
        guard !duplicateExists else {
            throw DataServiceError.duplicateRollID(identifier)
        }

        let student: Student
        if let existingStudent {
            student = existingStudent
            student.fullName = name
            student.rollID = identifier
            student.subjectGroup = group
            student.enrollmentDate = enrollmentDate
            student.academicNotes = academicNotes.trimmingCharacters(in: .whitespacesAndNewlines)
            student.updatedAt = .now
        } else {
            student = Student(
                fullName: name,
                rollID: identifier,
                subjectGroup: group,
                enrollmentDate: enrollmentDate,
                academicNotes: academicNotes.trimmingCharacters(in: .whitespacesAndNewlines)
            )
            context.insert(student)
        }

        try context.save()
        return student
    }

    static func deleteStudent(_ student: Student, in context: ModelContext) throws {
        context.delete(student)
        try context.save()
    }

    static func fetchStudents(in context: ModelContext) throws -> [Student] {
        try context.fetch(FetchDescriptor<Student>())
    }

    static func fetchAttendanceRecords(
        for student: Student? = nil,
        in context: ModelContext
    ) throws -> [AttendanceRecord] {
        try context.fetch(FetchDescriptor<AttendanceRecord>())
            .filter { record in
                guard let student else { return true }
                return record.student?.id == student.id
            }
            .sorted { $0.date > $1.date }
    }

    static func fetchAttendanceRecords(on date: Date, in context: ModelContext) throws -> [AttendanceRecord] {
        try fetchAttendanceRecords(in: context).filter {
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }
    }

    static func fetchNotes(for student: Student? = nil, in context: ModelContext) throws -> [StudentNote] {
        try context.fetch(FetchDescriptor<StudentNote>())
            .filter { note in
                guard let student else { return true }
                return note.student?.id == student.id
            }
            .sorted { $0.createdAt > $1.createdAt }
    }

    @discardableResult
    static func addNote(
        to student: Student,
        title: String,
        description: String,
        category: StudentNoteCategory,
        createdAt: Date = .now,
        in context: ModelContext
    ) throws -> StudentNote {
        let cleanedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedTitle.isEmpty else { throw DataServiceError.missingNoteTitle }
        guard !cleanedDescription.isEmpty else { throw DataServiceError.missingNoteDescription }

        let note = StudentNote(
            student: student,
            title: cleanedTitle,
            description: cleanedDescription,
            category: category,
            createdAt: createdAt
        )
        context.insert(note)
        try context.save()
        return note
    }

    static func updateNote(
        _ note: StudentNote,
        title: String,
        description: String,
        category: StudentNoteCategory,
        student: Student? = nil,
        createdAt: Date? = nil,
        in context: ModelContext
    ) throws {
        let cleanedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedTitle.isEmpty else { throw DataServiceError.missingNoteTitle }
        guard !cleanedDescription.isEmpty else { throw DataServiceError.missingNoteDescription }

        note.title = cleanedTitle
        note.description = cleanedDescription
        note.category = category.rawValue
        if let student {
            note.student = student
        }
        if let createdAt {
            note.createdAt = createdAt
        }
        try context.save()
    }

    static func deleteNote(_ note: StudentNote, in context: ModelContext) throws {
        context.delete(note)
        try context.save()
    }
}
