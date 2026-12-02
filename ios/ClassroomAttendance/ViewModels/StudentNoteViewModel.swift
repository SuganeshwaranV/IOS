import Foundation
import Observation
import SwiftData

enum StudentNoteFormField: Hashable {
    case title
    case student
    case description
}

struct StudentNoteFormValidation: Equatable {
    let errors: [StudentNoteFormField: String]

    var isValid: Bool { errors.isEmpty }
}

@Observable
final class StudentNoteViewModel {
    var searchText = ""
    var selectedCategory: StudentNoteCategory?

    var title: String
    var selectedStudentID: UUID?
    var noteDescription: String
    var category: StudentNoteCategory
    var createdAt: Date

    private(set) var validationErrors: [StudentNoteFormField: String] = [:]
    private(set) var errorMessage: String?
    private(set) var successMessage: String?
    private(set) var isSaving = false

    private let editingNote: StudentNote?

    var isEditing: Bool { editingNote != nil }

    init(note: StudentNote? = nil, student: Student? = nil) {
        editingNote = note
        title = note?.title ?? ""
        selectedStudentID = student?.id ?? note?.student?.id
        noteDescription = note?.description ?? ""
        category = StudentNoteCategory(rawValue: note?.category ?? "") ?? .academicProgress
        createdAt = note?.createdAt ?? .now
    }

    func filteredNotes(_ notes: [StudentNote], for studentID: UUID? = nil) -> [StudentNote] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return notes
            .filter { note in
                let matchesQuery = query.isEmpty
                    || note.title.localizedCaseInsensitiveContains(query)
                    || note.student?.fullName.localizedCaseInsensitiveContains(query) == true
                let matchesCategory = selectedCategory.map { note.category == $0.rawValue } ?? true
                let matchesStudent = studentID == nil || note.student?.id == studentID
                return matchesQuery && matchesCategory && matchesStudent
            }
            .sorted {
                if $0.createdAt == $1.createdAt {
                    return $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
                }
                return $0.createdAt > $1.createdAt
            }
    }

    static func validateForm(
        title: String,
        description: String,
        studentID: UUID?
    ) -> StudentNoteFormValidation {
        var errors: [StudentNoteFormField: String] = [:]
        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors[.title] = "Enter a note title."
        }
        if studentID == nil {
            errors[.student] = "Select a student for this note."
        }
        if description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors[.description] = "Enter a description."
        }
        return StudentNoteFormValidation(errors: errors)
    }

    static func notes(
        _ notes: [StudentNote],
        in category: StudentNoteCategory,
        limit: Int = 3
    ) -> [StudentNote] {
        Array(
            notes
                .filter { $0.category == category.rawValue }
                .sorted { $0.createdAt > $1.createdAt }
                .prefix(max(limit, 0))
        )
    }

    func clearError(for field: StudentNoteFormField) {
        validationErrors[field] = nil
        errorMessage = nil
    }

    @MainActor
    @discardableResult
    func save(students: [Student], in context: ModelContext) -> Bool {
        guard !isSaving else { return false }
        isSaving = true
        defer { isSaving = false }

        validationErrors = Self.validateForm(
            title: title,
            description: noteDescription,
            studentID: selectedStudentID
        ).errors
        errorMessage = nil
        successMessage = nil
        guard validationErrors.isEmpty else { return false }

        guard let selectedStudentID,
              let student = students.first(where: { $0.id == selectedStudentID }) else {
            validationErrors[.student] = "Select an available student."
            return false
        }

        do {
            if let editingNote {
                try DataService.updateNote(
                    editingNote,
                    title: title,
                    description: noteDescription,
                    category: category,
                    student: student,
                    createdAt: createdAt,
                    in: context
                )
                successMessage = "The note has been updated."
            } else {
                try DataService.addNote(
                    to: student,
                    title: title,
                    description: noteDescription,
                    category: category,
                    createdAt: createdAt,
                    in: context
                )
                successMessage = "The note has been saved."
            }
            return true
        } catch {
            errorMessage = error.localizedDescription
            if let dataError = error as? DataServiceError {
                switch dataError {
                case .missingNoteTitle:
                    validationErrors[.title] = error.localizedDescription
                case .missingNoteDescription:
                    validationErrors[.description] = error.localizedDescription
                default:
                    break
                }
            }
            return false
        }
    }

    @MainActor
    @discardableResult
    func delete(_ note: StudentNote, in context: ModelContext) -> Bool {
        errorMessage = nil
        do {
            try DataService.deleteNote(note, in: context)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func clearErrorMessage() {
        errorMessage = nil
    }
}
