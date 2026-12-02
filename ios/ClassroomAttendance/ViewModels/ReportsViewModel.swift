import Foundation
import Observation

enum ReportDateRangePreset: String, CaseIterable, Identifiable {
    case today = "Today"
    case last7Days = "Last 7 days"
    case last30Days = "Last 30 days"
    case thisMonth = "This month"
    case custom = "Custom"

    var id: String { rawValue }

    func range(
        referenceDate: Date = .now,
        customStartDate: Date = .now,
        customEndDate: Date = .now,
        calendar: Calendar = .current
    ) -> ReportDateRange {
        let today = calendar.startOfDay(for: referenceDate)
        switch self {
        case .today:
            return ReportDateRange(startDate: today, endDate: today)
        case .last7Days:
            return ReportDateRange(
                startDate: calendar.date(byAdding: .day, value: -6, to: today) ?? today,
                endDate: today
            )
        case .last30Days:
            return ReportDateRange(
                startDate: calendar.date(byAdding: .day, value: -29, to: today) ?? today,
                endDate: today
            )
        case .thisMonth:
            let components = calendar.dateComponents([.year, .month], from: today)
            let monthStart = calendar.date(from: components) ?? today
            let nextMonth = calendar.date(byAdding: .month, value: 1, to: monthStart) ?? monthStart
            let monthEnd = calendar.date(byAdding: .day, value: -1, to: nextMonth) ?? monthStart
            return ReportDateRange(startDate: monthStart, endDate: monthEnd)
        case .custom:
            return ReportDateRange(
                startDate: calendar.startOfDay(for: customStartDate),
                endDate: calendar.startOfDay(for: customEndDate)
            )
        }
    }
}

struct ReportDateRange: Equatable {
    let startDate: Date
    let endDate: Date

    func isValid(calendar: Calendar = .current) -> Bool {
        calendar.startOfDay(for: startDate) <= calendar.startOfDay(for: endDate)
    }

    var label: String {
        if Calendar.current.isDate(startDate, inSameDayAs: endDate) {
            return startDate.formatted(date: .abbreviated, time: .omitted)
        }
        return "\(startDate.formatted(date: .abbreviated, time: .omitted)) – \(endDate.formatted(date: .abbreviated, time: .omitted))"
    }
}

struct ReportSummary: Equatable {
    let totalEnrolledStudents: Int
    let attendanceEntries: Int
    let presentRecords: Int
    let absentRecords: Int
    let lateRecords: Int
    let attendancePercentage: Int
}

struct DailyAttendanceSummary: Identifiable, Equatable {
    let date: Date
    let present: Int
    let absent: Int
    let late: Int
    let attendancePercentage: Int

    var id: Date { date }
}

struct ReportDistributionEntry: Identifiable, Equatable {
    let status: AttendanceStatus
    let count: Int

    var id: String { status.rawValue }
}

struct StudentAttendancePerformance: Identifiable, Equatable {
    let id: UUID
    let studentName: String
    let rollID: String
    let presentDays: Int
    let absentDays: Int
    let lateDays: Int
    let recordedDays: Int
    let attendancePercentage: Int
}

@Observable
final class ReportsViewModel {
    var selectedPreset: ReportDateRangePreset = .today
    var customStartDate = Calendar.current.startOfDay(for: .now)
    var customEndDate = Calendar.current.startOfDay(for: .now)

    var selectedRange: ReportDateRange {
        selectedPreset.range(
            customStartDate: customStartDate,
            customEndDate: customEndDate
        )
    }

    var dateRangeError: String? {
        guard selectedPreset == .custom, !selectedRange.isValid() else { return nil }
        return "The start date must be on or before the end date."
    }

    func records(
        students: [Student],
        allRecords: [AttendanceRecord],
        calendar: Calendar = .current
    ) -> [AttendanceRecord] {
        guard selectedRange.isValid(calendar: calendar) else { return [] }
        return Self.records(
            allRecords,
            in: selectedRange,
            studentIDs: Set(students.map(\.id)),
            calendar: calendar
        )
    }

    func summary(
        students: [Student],
        allRecords: [AttendanceRecord],
        calendar: Calendar = .current
    ) -> ReportSummary {
        Self.summary(
            students: students,
            records: records(students: students, allRecords: allRecords, calendar: calendar)
        )
    }

    func dailySummaries(
        students: [Student],
        allRecords: [AttendanceRecord],
        calendar: Calendar = .current
    ) -> [DailyAttendanceSummary] {
        Self.dailySummaries(
            records: records(students: students, allRecords: allRecords, calendar: calendar),
            calendar: calendar
        )
    }

    func distribution(
        students: [Student],
        allRecords: [AttendanceRecord],
        calendar: Calendar = .current
    ) -> [ReportDistributionEntry] {
        Self.distribution(for: summary(students: students, allRecords: allRecords, calendar: calendar))
    }

    func studentPerformance(
        students: [Student],
        allRecords: [AttendanceRecord],
        calendar: Calendar = .current
    ) -> [StudentAttendancePerformance] {
        Self.studentPerformance(
            students: students,
            records: records(students: students, allRecords: allRecords, calendar: calendar)
        )
    }

    @MainActor
    func exportReport(
        summary: ReportSummary,
        range: ReportDateRange,
        students: [StudentAttendancePerformance],
        generatedAt: Date = .now
    ) throws -> URL {
        guard range.isValid() else { throw ReportExportError.invalidDateRange }
        return try ReportExportService.export(
            summary: summary,
            range: range,
            students: students,
            generatedAt: generatedAt
        )
    }

    static func records(
        _ records: [AttendanceRecord],
        in range: ReportDateRange,
        studentIDs: Set<UUID>? = nil,
        calendar: Calendar = .current
    ) -> [AttendanceRecord] {
        guard range.isValid(calendar: calendar) else { return [] }
        return AttendanceViewModel.records(
            records,
            from: range.startDate,
            through: range.endDate,
            studentIDs: studentIDs,
            calendar: calendar
        )
    }

    static func summary(students: [Student], records: [AttendanceRecord]) -> ReportSummary {
        summary(totalStudents: students.count, records: records)
    }

    static func summary(totalStudents: Int, records: [AttendanceRecord]) -> ReportSummary {
        let statistics = AttendanceViewModel.historyStatistics(
            totalStudents: totalStudents,
            records: records
        )
        let entryCount = statistics.present + statistics.absent + statistics.late
        return ReportSummary(
            totalEnrolledStudents: totalStudents,
            attendanceEntries: entryCount,
            presentRecords: statistics.present,
            absentRecords: statistics.absent,
            lateRecords: statistics.late,
            attendancePercentage: statistics.attendancePercentage
        )
    }

    static func dailySummaries(
        records: [AttendanceRecord],
        calendar: Calendar = .current
    ) -> [DailyAttendanceSummary] {
        Dictionary(grouping: records) { calendar.startOfDay(for: $0.date) }
            .map { date, dayRecords in
                let statistics = AttendanceViewModel.historyStatistics(records: dayRecords)
                return DailyAttendanceSummary(
                    date: date,
                    present: statistics.present,
                    absent: statistics.absent,
                    late: statistics.late,
                    attendancePercentage: statistics.attendancePercentage
                )
            }
            .sorted { $0.date < $1.date }
    }

    static func distribution(for summary: ReportSummary) -> [ReportDistributionEntry] {
        [
            ReportDistributionEntry(status: .present, count: summary.presentRecords),
            ReportDistributionEntry(status: .absent, count: summary.absentRecords),
            ReportDistributionEntry(status: .late, count: summary.lateRecords)
        ]
    }

    static func studentPerformance(
        students: [Student],
        records: [AttendanceRecord]
    ) -> [StudentAttendancePerformance] {
        var recordsByStudent: [UUID: [AttendanceRecord]] = [:]
        for record in records {
            guard let studentID = record.student?.id else { continue }
            recordsByStudent[studentID, default: []].append(record)
        }

        return students
            .map { student in
                let studentRecords = recordsByStudent[student.id] ?? []
                let statistics = AttendanceViewModel.historyStatistics(records: studentRecords)
                let recordedDays = statistics.present + statistics.absent + statistics.late
                return StudentAttendancePerformance(
                    id: student.id,
                    studentName: student.fullName,
                    rollID: student.rollID,
                    presentDays: statistics.present,
                    absentDays: statistics.absent,
                    lateDays: statistics.late,
                    recordedDays: recordedDays,
                    attendancePercentage: statistics.attendancePercentage
                )
            }
            .sorted {
                if $0.attendancePercentage != $1.attendancePercentage {
                    return $0.attendancePercentage > $1.attendancePercentage
                }
                if $0.recordedDays != $1.recordedDays {
                    return $0.recordedDays > $1.recordedDays
                }
                return $0.studentName.localizedCaseInsensitiveCompare($1.studentName) == .orderedAscending
            }
    }

    static func recordsOnDate(
        _ records: [AttendanceRecord],
        date: Date,
        studentIDs: Set<UUID>? = nil
    ) -> [AttendanceRecord] {
        AttendanceViewModel.recordsOnDate(records, date: date, studentIDs: studentIDs)
    }

    static func statistics(totalStudents: Int, records: [AttendanceRecord], on date: Date) -> DashboardStats {
        AttendanceViewModel.statistics(
            totalStudents: totalStudents,
            statuses: recordsOnDate(records, date: date).map(\.status)
        )
    }
}
