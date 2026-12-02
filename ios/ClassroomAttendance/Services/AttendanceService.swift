import Foundation
import SwiftData

enum AttendanceServiceError: Error, Equatable, LocalizedError {
    case futureDate

    var errorDescription: String? {
        switch self {
        case .futureDate:
            return "Attendance cannot be recorded for a future date."
        }
    }
}

enum AttendanceService {
    @MainActor
    static func mark(
        student: Student,
        date: Date,
        status: AttendanceStatus,
        in context: ModelContext
    ) throws {
        let calendar = Calendar.current
        let day = calendar.startOfDay(for: date)
        guard day <= calendar.startOfDay(for: .now) else {
            throw AttendanceServiceError.futureDate
        }

        let records = try DataService.fetchAttendanceRecords(for: student, in: context)
        if let existing = records.first(where: {
            calendar.isDate($0.date, inSameDayAs: day)
        }) {
            existing.status = status
        } else {
            let record = AttendanceRecord(student: student, date: day, status: status)
            context.insert(record)
        }
        try context.save()
    }

    @MainActor
    static func updateRemarks(
        for record: AttendanceRecord,
        remarks: String?,
        in context: ModelContext
    ) throws {
        record.remarks = remarks?.trimmingCharacters(in: .whitespacesAndNewlines)
        try context.save()
    }

    @MainActor
    static func delete(_ record: AttendanceRecord, in context: ModelContext) throws {
        context.delete(record)
        try context.save()
    }

    /// Calculates present attendance as a percentage of recorded attendance days.
    static func percentage(present: Int, total: Int) -> Int {
        guard total > 0 else { return 0 }
        return Int((Double(present) / Double(total) * 100).rounded())
    }
}
