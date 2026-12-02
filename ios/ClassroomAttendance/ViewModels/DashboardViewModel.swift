import Foundation
import Observation
import SwiftData

struct DashboardStats: Equatable {
    let totalStudents: Int
    let present: Int
    let absent: Int
    let late: Int
    let unmarked: Int
    let attendancePercentage: Int

    init(
        totalStudents: Int,
        present: Int,
        absent: Int,
        late: Int,
        unmarked: Int = 0,
        attendancePercentage: Int
    ) {
        self.totalStudents = totalStudents
        self.present = present
        self.absent = absent
        self.late = late
        self.unmarked = unmarked
        self.attendancePercentage = attendancePercentage
    }
}

@Observable
final class DashboardViewModel {
    private(set) var students: [Student] = []
    private(set) var attendanceRecords: [AttendanceRecord] = []
    private(set) var notes: [StudentNote] = []
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    private(set) var errorMessage: String?

    var todayStats: DashboardStats {
        Self.todayStatistics(students: students, records: attendanceRecords, on: .now)
    }

    var markedTodayCount: Int {
        todayStats.present + todayStats.absent + todayStats.late
    }

    var recentNotes: [StudentNote] {
        Array(notes.prefix(5))
    }

    var greeting: String {
        Self.greeting(at: .now)
    }

    @MainActor
    func refresh(in context: ModelContext) async {
        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil
        await Task.yield()

        do {
            let fetchedStudents = try DataService.fetchStudents(in: context)
            let fetchedAttendance = try DataService.fetchAttendanceRecords(on: .now, in: context)
            let fetchedNotes = try DataService.fetchNotes(in: context)

            students = fetchedStudents
            attendanceRecords = fetchedAttendance
            notes = fetchedNotes
            hasLoaded = true
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    static func statistics(totalStudents: Int, statuses: [AttendanceStatus]) -> DashboardStats {
        AttendanceViewModel.statistics(totalStudents: totalStudents, statuses: statuses)
    }

    static func todayStatistics(
        students: [Student],
        records: [AttendanceRecord],
        on date: Date,
        calendar: Calendar = .current
    ) -> DashboardStats {
        AttendanceViewModel.dailyStatistics(students: students, records: records, on: date, calendar: calendar)
    }

    static func greeting(at date: Date, calendar: Calendar = .current) -> String {
        let hour = calendar.component(.hour, from: date)
        if hour < 12 { return "Good morning" }
        if hour < 17 { return "Good afternoon" }
        return "Good evening"
    }
}
