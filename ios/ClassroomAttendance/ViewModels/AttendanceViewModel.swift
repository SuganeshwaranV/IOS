import Foundation
import Observation
import SwiftData

struct AttendanceFeedback {
    let title: String
    let message: String
}

@Observable
final class AttendanceViewModel {
    var selectedDate = Date.now
    private(set) var hasLoaded = false
    private(set) var isLoading = false
    private(set) var isSaving = false
    private(set) var loadingError: String?
    private(set) var feedback: AttendanceFeedback?

    @MainActor
    func load(in context: ModelContext) async {
        guard !hasLoaded, !isLoading else { return }

        isLoading = true
        loadingError = nil
        await Task.yield()

        do {
            _ = try DataService.fetchStudents(in: context)
            _ = try DataService.fetchAttendanceRecords(in: context)
            hasLoaded = true
        } catch {
            loadingError = error.localizedDescription
        }

        isLoading = false
    }

    @MainActor
    func mark(
        _ status: AttendanceStatus,
        for student: Student,
        in context: ModelContext
    ) async {
        guard !isSaving else { return }

        isSaving = true
        defer { isSaving = false }
        await Task.yield()

        do {
            try AttendanceService.mark(student: student, date: selectedDate, status: status, in: context)
            feedback = AttendanceFeedback(
                title: "Attendance saved",
                message: "\(student.fullName) marked \(status.rawValue) for \(selectedDate.formatted(date: .abbreviated, time: .omitted))."
            )
        } catch {
            feedback = AttendanceFeedback(
                title: "Couldn't save attendance",
                message: error.localizedDescription
            )
        }
    }

    func clearFeedback() {
        feedback = nil
    }

    static func dailyStatistics(
        students: [Student],
        records: [AttendanceRecord],
        on date: Date,
        calendar: Calendar = .current
    ) -> DashboardStats {
        let studentIDs = Set(students.map(\.id))
        let dayRecords = recordsOnDate(records, date: date, studentIDs: studentIDs, calendar: calendar)
        return statistics(totalStudents: students.count, statuses: dayRecords.map(\.status))
    }

    static func statistics(totalStudents: Int, statuses: [AttendanceStatus]) -> DashboardStats {
        let present = statuses.filter { $0 == .present }.count
        let absent = statuses.filter { $0 == .absent }.count
        let late = statuses.filter { $0 == .late }.count
        let recordedDays = present + absent + late

        return DashboardStats(
            totalStudents: totalStudents,
            present: present,
            absent: absent,
            late: late,
            unmarked: max(totalStudents - recordedDays, 0),
            attendancePercentage: AttendanceService.percentage(present: present, total: recordedDays)
        )
    }

    static func historyStatistics(
        totalStudents: Int = 1,
        records: [AttendanceRecord]
    ) -> DashboardStats {
        let distinctRecords = uniqueRecords(records)
        return statistics(totalStudents: totalStudents, statuses: distinctRecords.map(\.status))
    }

    static func recordsOnDate(
        _ records: [AttendanceRecord],
        date: Date,
        studentIDs: Set<UUID>? = nil,
        calendar: Calendar = .current
    ) -> [AttendanceRecord] {
        let matchingDate = records.filter { calendar.isDate($0.date, inSameDayAs: date) }
        return uniqueRecords(matchingDate, studentIDs: studentIDs, calendar: calendar)
    }

    static func records(
        _ records: [AttendanceRecord],
        from startDate: Date,
        through endDate: Date,
        studentIDs: Set<UUID>? = nil,
        calendar: Calendar = .current
    ) -> [AttendanceRecord] {
        let start = calendar.startOfDay(for: startDate)
        let end = calendar.startOfDay(for: endDate)
        guard start <= end,
              let endExclusive = calendar.date(byAdding: .day, value: 1, to: end) else {
            return []
        }

        return uniqueRecords(
            records.filter { $0.date >= start && $0.date < endExclusive },
            studentIDs: studentIDs,
            calendar: calendar
        )
        .sorted { $0.date < $1.date }
    }

    static func historyRecords(
        _ records: [AttendanceRecord],
        through date: Date,
        calendar: Calendar = .current
    ) -> [AttendanceRecord] {
        let dayAfterSelection = calendar.date(
            byAdding: .day,
            value: 1,
            to: calendar.startOfDay(for: date)
        ) ?? date

        return uniqueRecords(records.filter { $0.date < dayAfterSelection }, calendar: calendar)
            .sorted { $0.date > $1.date }
    }

    static func statusesByStudent(from records: [AttendanceRecord]) -> [UUID: AttendanceStatus] {
        var statuses: [UUID: AttendanceStatus] = [:]
        for record in uniqueRecords(records) {
            guard let studentID = record.student?.id else { continue }
            statuses[studentID] = record.status
        }
        return statuses
    }

    private static func uniqueRecords(
        _ records: [AttendanceRecord],
        studentIDs: Set<UUID>? = nil,
        calendar: Calendar = .current
    ) -> [AttendanceRecord] {
        var seen = Set<RecordDay>()
        var unique: [AttendanceRecord] = []

        for record in records {
            guard let studentID = record.student?.id else { continue }
            if let studentIDs, !studentIDs.contains(studentID) { continue }

            let key = RecordDay(studentID: studentID, day: calendar.startOfDay(for: record.date))
            guard seen.insert(key).inserted else { continue }
            unique.append(record)
        }

        return unique
    }

    private struct RecordDay: Hashable {
        let studentID: UUID
        let day: Date
    }
}
