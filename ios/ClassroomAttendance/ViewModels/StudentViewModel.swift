import Foundation
import Observation

enum StudentAttendanceFilter: String, CaseIterable, Identifiable, Equatable {
    case all
    case present
    case absent
    case late
    case notMarked

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All statuses"
        case .present: return "Present"
        case .absent: return "Absent"
        case .late: return "Late"
        case .notMarked: return "Not marked"
        }
    }

    var status: AttendanceStatus? {
        switch self {
        case .all, .notMarked: return nil
        case .present: return .present
        case .absent: return .absent
        case .late: return .late
        }
    }
}

enum StudentSortOrder: Equatable {
    case name
    case rollID
}

enum StudentFormField: Hashable {
    case fullName
    case rollID
    case subjectGroup
}

struct StudentFormValidation: Equatable {
    let errors: [StudentFormField: String]

    var isValid: Bool { errors.isEmpty }
}

@Observable
final class StudentViewModel {
    var searchText = ""
    var selectedSubjectGroup: String?
    var selectedStatus: StudentAttendanceFilter = .all
    var sortOrder: StudentSortOrder = .name

    var hasActiveFilters: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || selectedSubjectGroup != nil
            || selectedStatus != .all
    }

    func filteredStudents(_ students: [Student], on date: Date = .now) -> [Student] {
        students
            .filter {
                Self.matches(
                    $0,
                    query: searchText,
                    subjectGroup: selectedSubjectGroup,
                    statusFilter: selectedStatus,
                    date: date
                )
            }
            .sorted {
                switch sortOrder {
                case .name:
                    return $0.fullName.localizedCaseInsensitiveCompare($1.fullName) == .orderedAscending
                case .rollID:
                    return $0.rollID.localizedCaseInsensitiveCompare($1.rollID) == .orderedAscending
                }
            }
    }

    func clearFilters() {
        searchText = ""
        selectedSubjectGroup = nil
        selectedStatus = .all
    }

    func toggleSortOrder() {
        sortOrder = sortOrder == .name ? .rollID : .name
    }

    static func subjectGroups(in students: [Student]) -> [String] {
        Array(Set(students.map(\.subjectGroup)))
            .sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    static func attendanceStatus(for student: Student, on date: Date, calendar: Calendar = .current) -> AttendanceStatus? {
        student.attendanceRecords.first {
            calendar.isDate($0.date, inSameDayAs: date)
        }?.status
    }

    static func attendanceStatistics(for student: Student) -> DashboardStats {
        AttendanceViewModel.historyStatistics(records: student.attendanceRecords)
    }

    static func recentAttendanceRecords(for student: Student, limit: Int = 3) -> [AttendanceRecord] {
        Array(student.attendanceRecords.sorted { $0.date > $1.date }.prefix(max(limit, 0)))
    }

    static func recentNotes(for student: Student, limit: Int = 3) -> [StudentNote] {
        Array(student.notes.sorted { $0.createdAt > $1.createdAt }.prefix(max(limit, 0)))
    }

    static func validateForm(
        fullName: String,
        rollID: String,
        subjectGroup: String
    ) -> StudentFormValidation {
        var errors: [StudentFormField: String] = [:]
        let name = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        if name.isEmpty {
            errors[.fullName] = "Enter the student's full name."
        } else if !name.unicodeScalars.contains(where: { CharacterSet.letters.contains($0) }) {
            errors[.fullName] = "Enter a valid student name."
        }
        if rollID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors[.rollID] = "Enter a roll ID."
        }
        if subjectGroup.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors[.subjectGroup] = "Enter a class or subject group."
        }
        return StudentFormValidation(errors: errors)
    }

    static func field(for error: Error) -> StudentFormField? {
        guard let error = error as? DataServiceError else { return nil }
        switch error {
        case .missingStudentName:
            return .fullName
        case .missingRollID, .duplicateRollID(_):
            return .rollID
        case .missingSubjectGroup:
            return .subjectGroup
        case .missingNoteTitle, .missingNoteDescription:
            return nil
        }
    }

    static func matches(
        _ student: Student,
        query: String,
        subjectGroup: String?,
        statusFilter: StudentAttendanceFilter,
        date: Date,
        calendar: Calendar = .current
    ) -> Bool {
        guard matchesSearchAndGroup(student, query: query, subjectGroup: subjectGroup) else {
            return false
        }

        let status = attendanceStatus(for: student, on: date, calendar: calendar)
        switch statusFilter {
        case .all: return true
        case .present: return status == .present
        case .absent: return status == .absent
        case .late: return status == .late
        case .notMarked: return status == nil
        }
    }

    static func matches(
        _ student: Student,
        query: String,
        subjectGroup: String?,
        status: AttendanceStatus?,
        date: Date
    ) -> Bool {
        guard matchesSearchAndGroup(student, query: query, subjectGroup: subjectGroup) else {
            return false
        }
        return status == nil || attendanceStatus(for: student, on: date) == status
    }

    private static func matchesSearchAndGroup(
        _ student: Student,
        query: String,
        subjectGroup: String?
    ) -> Bool {
        let search = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let matchesSearch = search.isEmpty
            || student.fullName.localizedCaseInsensitiveContains(search)
            || student.rollID.localizedCaseInsensitiveContains(search)
        let matchesGroup = subjectGroup == nil
            || student.subjectGroup.localizedCaseInsensitiveCompare(subjectGroup ?? "") == .orderedSame
        return matchesSearch && matchesGroup
    }
}
