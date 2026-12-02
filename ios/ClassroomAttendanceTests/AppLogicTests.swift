import Foundation
import SwiftData
import XCTest
@testable import ClassroomAttendance

final class AppLogicTests: XCTestCase {
    func testAuthenticationServiceAcceptsPrototypeCredentialsOnly() {
        let service = AuthenticationService()

        XCTAssertNoThrow(try service.authenticate(username: " Educator ", password: "classroom123"))
        XCTAssertThrowsError(try service.authenticate(username: "educator", password: "incorrect")) {
            XCTAssertEqual($0 as? AuthenticationError, .invalidCredentials)
        }
        XCTAssertThrowsError(try service.authenticate(username: " ", password: "classroom123")) {
            XCTAssertEqual($0 as? AuthenticationError, .emptyUsername)
        }
        XCTAssertThrowsError(try service.authenticate(username: "educator", password: "")) {
            XCTAssertEqual($0 as? AuthenticationError, .emptyPassword)
        }
    }

    @MainActor
    func testAuthenticationViewModelLoginLogoutAndFreshSessionState() async {
        let authentication = AuthenticationViewModel()
        XCTAssertFalse(authentication.isAuthenticated)

        await authentication.login(username: "educator", password: "wrong")
        XCTAssertFalse(authentication.isAuthenticated)
        XCTAssertEqual(authentication.errorMessage, AuthenticationError.invalidCredentials.localizedDescription)

        await authentication.login(username: "educator", password: "classroom123")
        XCTAssertTrue(authentication.isAuthenticated)
        XCTAssertNotNil(authentication.successMessage)

        authentication.logout()
        XCTAssertFalse(authentication.isAuthenticated)
        XCTAssertNil(authentication.successMessage)
        XCTAssertFalse(AuthenticationViewModel().isAuthenticated)
    }

    @MainActor
    func testLogoutPreservesStudentDataAndAllowsAnotherLogin() async throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)
        _ = try DataService.saveStudent(
            fullName: "Ari Shah",
            rollID: "A-1",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )
        let authentication = AuthenticationViewModel()
        await authentication.login(username: "educator", password: "classroom123")
        XCTAssertTrue(authentication.isAuthenticated)

        authentication.logout()
        XCTAssertFalse(authentication.isAuthenticated)
        XCTAssertEqual(try DataService.fetchStudents(in: context).count, 1)

        await authentication.login(username: "educator", password: "classroom123")
        XCTAssertTrue(authentication.isAuthenticated)
    }

    func testSettingsProfilePersistsAndBiometricPreferenceRespectsAvailability() throws {
        let suiteName = "SettingsViewModelTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let unavailable = BiometricAvailability(
            isAvailable: false,
            name: "Biometrics",
            symbol: "lock.shield",
            unavailableMessage: "Unavailable for this test."
        )
        let settings = SettingsViewModel(defaults: defaults, biometricAvailability: unavailable)
        XCTAssertFalse(settings.setBiometricLoginEnabled(true))
        XCTAssertFalse(settings.biometricLoginEnabled)
        XCTAssertFalse(BiometricAuthenticationService.preferenceIsEnabled(defaults: defaults))
        XCTAssertFalse(settings.updateEducatorName("  "))
        XCTAssertTrue(settings.updateEducatorName("  Alex Morgan  "))

        let reloaded = SettingsViewModel(defaults: defaults, biometricAvailability: unavailable)
        XCTAssertEqual(reloaded.educatorName, "Alex Morgan")

        let available = BiometricAvailability(
            isAvailable: true,
            name: "Face ID",
            symbol: "faceid",
            unavailableMessage: nil
        )
        let supportedSettings = SettingsViewModel(defaults: defaults, biometricAvailability: available)
        XCTAssertTrue(supportedSettings.setBiometricLoginEnabled(true))
        XCTAssertTrue(supportedSettings.biometricLoginEnabled)
        XCTAssertTrue(BiometricAuthenticationService.preferenceIsEnabled(defaults: defaults))
    }

    @MainActor
    func testDataServiceRejectsDuplicateRollIDsIgnoringCase() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)
        try DataService.saveStudent(
            fullName: "Riya Patel",
            rollID: "AB-14",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )

        XCTAssertThrowsError(try DataService.saveStudent(
            fullName: "Ari Shah",
            rollID: " ab-14 ",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )) { error in
            XCTAssertEqual(error as? DataServiceError, .duplicateRollID("ab-14"))
        }
    }

    @MainActor
    func testDataServiceRejectsMissingRequiredStudentFields() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)

        XCTAssertThrowsError(try DataService.saveStudent(
            fullName: " ",
            rollID: "A-1",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )) { error in
            XCTAssertEqual(error as? DataServiceError, .missingStudentName)
        }
        XCTAssertThrowsError(try DataService.saveStudent(
            fullName: "Ari",
            rollID: "",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )) { error in
            XCTAssertEqual(error as? DataServiceError, .missingRollID)
        }
    }

    func testAttendancePercentageHandlesEmptyAndPartialAttendance() {
        XCTAssertEqual(AttendanceService.percentage(present: 0, total: 0), 0)
        XCTAssertEqual(AttendanceService.percentage(present: 2, total: 3), 67)
    }

    func testReportDatePresetsAndCustomRangeValidationUseCalendarDays() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
        let referenceDate = try XCTUnwrap(calendar.date(
            from: DateComponents(year: 2026, month: 11, day: 27, hour: 15)
        ))
        let today = calendar.startOfDay(for: referenceDate)
        let todayRange = ReportDateRangePreset.today.range(
            referenceDate: referenceDate,
            calendar: calendar
        )
        let last7Days = ReportDateRangePreset.last7Days.range(
            referenceDate: referenceDate,
            calendar: calendar
        )
        let last30Days = ReportDateRangePreset.last30Days.range(
            referenceDate: referenceDate,
            calendar: calendar
        )
        let thisMonth = ReportDateRangePreset.thisMonth.range(
            referenceDate: referenceDate,
            calendar: calendar
        )

        XCTAssertEqual(todayRange.startDate, today)
        XCTAssertEqual(todayRange.endDate, today)
        XCTAssertEqual(last7Days.startDate, calendar.date(byAdding: .day, value: -6, to: today))
        XCTAssertEqual(last7Days.endDate, today)
        XCTAssertEqual(last30Days.startDate, calendar.date(byAdding: .day, value: -29, to: today))
        XCTAssertEqual(last30Days.endDate, today)
        XCTAssertEqual(calendar.component(.day, from: thisMonth.startDate), 1)
        XCTAssertEqual(calendar.component(.day, from: thisMonth.endDate), 30)

        let custom = ReportDateRangePreset.custom.range(
            referenceDate: referenceDate,
            customStartDate: today,
            customEndDate: today,
            calendar: calendar
        )
        XCTAssertTrue(custom.isValid(calendar: calendar))
        XCTAssertFalse(
            ReportDateRange(startDate: thisMonth.endDate, endDate: thisMonth.startDate)
                .isValid(calendar: calendar)
        )

        let viewModel = ReportsViewModel()
        viewModel.selectedPreset = .custom
        viewModel.customStartDate = thisMonth.endDate
        viewModel.customEndDate = thisMonth.startDate
        XCTAssertNotNil(viewModel.dateRangeError)
    }

    func testReportSummariesChartsAndPerformanceUseUniqueCalendarDayRecords() throws {
        let calendar = Calendar.current
        let day1 = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 5, day: 10)))
        let day2 = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 5, day: 11)))
        let first = Student(fullName: "Ari Shah", rollID: "A-1", subjectGroup: "Science")
        let second = Student(fullName: "Riya Patel", rollID: "A-2", subjectGroup: "Science")
        let unmarked = Student(fullName: "Noah Kim", rollID: "A-3", subjectGroup: "Science")
        let records = [
            AttendanceRecord(student: first, date: day1, status: .present),
            AttendanceRecord(student: first, date: day1.addingTimeInterval(60), status: .absent),
            AttendanceRecord(student: first, date: day2, status: .absent),
            AttendanceRecord(student: second, date: day2, status: .late)
        ]
        let range = ReportDateRange(startDate: day1, endDate: day2)
        let selectedRecords = ReportsViewModel.records(
            records,
            in: range,
            studentIDs: Set([first.id, second.id, unmarked.id]),
            calendar: calendar
        )

        XCTAssertEqual(selectedRecords.count, 3)
        let summary = ReportsViewModel.summary(
            students: [first, second, unmarked],
            records: selectedRecords
        )
        XCTAssertEqual(summary.totalEnrolledStudents, 3)
        XCTAssertEqual(summary.attendanceEntries, 3)
        XCTAssertEqual(summary.presentRecords, 1)
        XCTAssertEqual(summary.absentRecords, 1)
        XCTAssertEqual(summary.lateRecords, 1)
        XCTAssertEqual(summary.attendancePercentage, 33)

        let daily = ReportsViewModel.dailySummaries(records: selectedRecords, calendar: calendar)
        XCTAssertEqual(daily.count, 2)
        XCTAssertEqual(daily[0].attendancePercentage, 100)
        XCTAssertEqual(daily[1].attendancePercentage, 0)
        XCTAssertEqual(
            ReportsViewModel.distribution(for: summary).map(\.count),
            [1, 1, 1]
        )

        let performance = ReportsViewModel.studentPerformance(
            students: [first, second, unmarked],
            records: selectedRecords
        )
        XCTAssertEqual(performance.first?.id, first.id)
        XCTAssertEqual(performance.first?.attendancePercentage, 50)
        XCTAssertEqual(performance.first?.presentDays, 1)
        XCTAssertEqual(performance.first?.absentDays, 1)
        XCTAssertEqual(performance.first(where: { $0.id == second.id })?.lateDays, 1)
        XCTAssertEqual(performance.first(where: { $0.id == unmarked.id })?.attendancePercentage, 0)
        XCTAssertTrue(ReportsViewModel.dailySummaries(records: []).isEmpty)
        let emptySummary = ReportsViewModel.summary(students: [], records: [])
        XCTAssertEqual(emptySummary.attendanceEntries, 0)
        XCTAssertEqual(emptySummary.attendancePercentage, 0)
        XCTAssertEqual(
            ReportsViewModel.studentPerformance(students: [unmarked], records: []).first?.attendancePercentage,
            0
        )

        records[0].status = .absent
        let refreshedSummary = ReportsViewModel.summary(
            students: [first, second, unmarked],
            records: ReportsViewModel.records(
                records,
                in: range,
                studentIDs: Set([first.id, second.id, unmarked.id]),
                calendar: calendar
            )
        )
        XCTAssertEqual(refreshedSummary.presentRecords, 0)
        XCTAssertEqual(refreshedSummary.absentRecords, 2)

        let invalidRecords = ReportsViewModel.records(
            records,
            in: ReportDateRange(startDate: day2, endDate: day1),
            calendar: calendar
        )
        XCTAssertTrue(invalidRecords.isEmpty)
    }

    @MainActor
    func testReportPDFExportProducesPDFDocumentData() throws {
        let range = ReportDateRange(startDate: .now, endDate: .now)
        let summary = ReportSummary(
            totalEnrolledStudents: 1,
            attendanceEntries: 1,
            presentRecords: 1,
            absentRecords: 0,
            lateRecords: 0,
            attendancePercentage: 100
        )
        let data = ReportExportService.makePDF(
            summary: summary,
            range: range,
            students: [],
            generatedAt: .now
        )

        XCTAssertEqual(String(decoding: data.prefix(4), as: UTF8.self), "%PDF")
    }

    func testDashboardStatisticsAreBasedOnRecordedStatuses() {
        let result = DashboardViewModel.statistics(
            totalStudents: 8,
            statuses: [.present, .present, .absent, .late]
        )

        XCTAssertEqual(result, DashboardStats(
            totalStudents: 8,
            present: 2,
            absent: 1,
            late: 1,
            unmarked: 4,
            attendancePercentage: 50
        ))
    }

    func testTodayDashboardStatisticsExcludeOtherDaysAndAvoidDuplicateStudents() {
        let first = Student(fullName: "Ari Shah", rollID: "A-1", subjectGroup: "Science")
        let second = Student(fullName: "Riya Patel", rollID: "A-2", subjectGroup: "Science")
        let third = Student(fullName: "Noah Kim", rollID: "A-3", subjectGroup: "Science")
        let unmarked = Student(fullName: "Mia Chen", rollID: "A-4", subjectGroup: "Science")
        let outsideRoster = Student(fullName: "Sam Lee", rollID: "A-5", subjectGroup: "Science")
        let today = Date.now
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today) ?? .distantPast
        let records = [
            AttendanceRecord(student: first, date: today, status: .present),
            AttendanceRecord(student: first, date: today, status: .absent),
            AttendanceRecord(student: second, date: today, status: .absent),
            AttendanceRecord(student: third, date: today, status: .late),
            AttendanceRecord(student: first, date: yesterday, status: .present),
            AttendanceRecord(student: outsideRoster, date: today, status: .present)
        ]

        let result = AttendanceViewModel.dailyStatistics(
            students: [first, second, third, unmarked],
            records: records,
            on: today
        )
        let dashboardResult = DashboardViewModel.todayStatistics(
            students: [first, second, third, unmarked],
            records: records,
            on: today
        )

        XCTAssertEqual(dashboardResult, result)
        XCTAssertEqual(result.totalStudents, 4)
        XCTAssertEqual(result.present, 1)
        XCTAssertEqual(result.absent, 1)
        XCTAssertEqual(result.late, 1)
        XCTAssertEqual(result.unmarked, 1)
        XCTAssertEqual(result.attendancePercentage, 33)
        XCTAssertEqual(
            AttendanceViewModel.statistics(totalStudents: 1, statuses: [.present, .absent]).unmarked,
            0
        )
    }

    func testTodayDashboardStatisticsAreZeroSafeWithNoStudents() {
        let result = DashboardViewModel.todayStatistics(students: [], records: [], on: .now)

        XCTAssertEqual(result.totalStudents, 0)
        XCTAssertEqual(result.present, 0)
        XCTAssertEqual(result.unmarked, 0)
        XCTAssertEqual(result.attendancePercentage, 0)
    }

    @MainActor
    func testDashboardRefreshLoadsPersistedDataAndReflectsLaterChanges() async throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)
        let student = try DataService.saveStudent(
            fullName: "Ari Shah",
            rollID: "A-1",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )
        try AttendanceService.mark(student: student, date: .now, status: .present, in: context)
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .distantPast
        try AttendanceService.mark(student: student, date: yesterday, status: .absent, in: context)
        try DataService.addNote(
            to: student,
            title: "Great work",
            description: "Contributed to the discussion.",
            category: .participation,
            in: context
        )
        context.insert(StudentNote(
            student: student,
            title: "Older note",
            description: "Earlier observation.",
            category: .general,
            createdAt: Date(timeIntervalSince1970: 0)
        ))
        try context.save()

        let viewModel = DashboardViewModel()
        await viewModel.refresh(in: context)

        XCTAssertTrue(viewModel.hasLoaded)
        XCTAssertEqual(viewModel.todayStats.totalStudents, 1)
        XCTAssertEqual(viewModel.todayStats.present, 1)
        XCTAssertEqual(viewModel.todayStats.absent, 0)
        XCTAssertEqual(viewModel.attendanceRecords.count, 1)
        XCTAssertEqual(viewModel.recentNotes.first?.title, "Great work")
        XCTAssertEqual(viewModel.recentNotes.count, 2)

        try AttendanceService.mark(student: student, date: .now, status: .absent, in: context)
        await viewModel.refresh(in: context)
        XCTAssertEqual(viewModel.todayStats.present, 0)
        XCTAssertEqual(viewModel.todayStats.absent, 1)
        XCTAssertEqual(viewModel.todayStats.attendancePercentage, 0)

        _ = try DataService.saveStudent(
            fullName: "Riya Patel",
            rollID: "A-2",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )
        await viewModel.refresh(in: context)

        XCTAssertEqual(viewModel.todayStats.totalStudents, 2)
        XCTAssertEqual(viewModel.todayStats.unmarked, 1)
        XCTAssertEqual(viewModel.todayStats.attendancePercentage, 0)
    }

    @MainActor
    func testAttendanceMarkingUpdatesRatherThanDuplicatesSameDayRecord() throws {
        let container = try ModelContainer(
            for: Student.self,
            AttendanceRecord.self,
            StudentNote.self,
            Certificate.self,
            CertificateAuditEntry.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = ModelContext(container)
        let student = Student(fullName: "Ari Shah", rollID: "A-1", subjectGroup: "Science")
        context.insert(student)

        try AttendanceService.mark(student: student, date: .now, status: .present, in: context)
        try AttendanceService.mark(student: student, date: .now, status: .late, in: context)

        let record = try XCTUnwrap(student.attendanceRecords.first)
        XCTAssertEqual(student.attendanceRecords.count, 1)
        XCTAssertEqual(record.status, .late)
        XCTAssertEqual(record.student?.id, student.id)
        XCTAssertTrue(Calendar.current.isDate(record.date, inSameDayAs: .now))
    }

    @MainActor
    func testAttendanceViewModelChangesExistingSelectedDayRecordAndReportsSuccess() async throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)
        let student = try DataService.saveStudent(
            fullName: "Ari Shah",
            rollID: "A-1",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )
        let selectedDate = Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .distantPast
        let viewModel = AttendanceViewModel()
        viewModel.selectedDate = selectedDate

        await viewModel.mark(.present, for: student, in: context)
        XCTAssertEqual(viewModel.feedback?.title, "Attendance saved")

        await viewModel.mark(.absent, for: student, in: context)
        let records = try DataService.fetchAttendanceRecords(for: student, in: context)
        XCTAssertEqual(records.count, 1)
        XCTAssertEqual(records.first?.status, .absent)
        XCTAssertEqual(records.first?.student?.id, student.id)
        XCTAssertTrue(Calendar.current.isDate(records[0].date, inSameDayAs: selectedDate))

        viewModel.selectedDate = .now
        await viewModel.mark(.late, for: student, in: context)
        let allRecords = try DataService.fetchAttendanceRecords(for: student, in: context)
        XCTAssertEqual(allRecords.count, 2)
        XCTAssertEqual(
            allRecords.first(where: { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) })?.status,
            .absent
        )
        XCTAssertEqual(
            allRecords.first(where: { Calendar.current.isDate($0.date, inSameDayAs: .now) })?.status,
            .late
        )
    }

    @MainActor
    func testAttendanceServiceRejectsFutureDates() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)
        let student = try DataService.saveStudent(
            fullName: "Ari Shah",
            rollID: "A-1",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .distantFuture

        XCTAssertThrowsError(try AttendanceService.mark(
            student: student,
            date: tomorrow,
            status: .present,
            in: context
        )) { error in
            XCTAssertEqual(error as? AttendanceServiceError, .futureDate)
        }
    }

    func testAttendanceHistoryDeduplicatesDaysAndUsesRecordedDayPercentage() {
        let student = Student(fullName: "Ari Shah", rollID: "A-1", subjectGroup: "Science")
        let today = Calendar.current.startOfDay(for: .now)
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today) ?? .distantPast
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: today) ?? .distantPast
        let records = [
            AttendanceRecord(student: student, date: today, status: .present),
            AttendanceRecord(student: student, date: today, status: .absent),
            AttendanceRecord(student: student, date: yesterday, status: .absent),
            AttendanceRecord(student: student, date: twoDaysAgo, status: .late)
        ]

        let history = AttendanceViewModel.historyRecords(records, through: .now)
        let summary = AttendanceViewModel.historyStatistics(records: history)

        XCTAssertEqual(history.count, 3)
        XCTAssertTrue(history[0].date >= history[1].date)
        XCTAssertEqual(summary.present, 1)
        XCTAssertEqual(summary.absent, 1)
        XCTAssertEqual(summary.late, 1)
        XCTAssertEqual(summary.attendancePercentage, 33)
        XCTAssertEqual(AttendanceService.percentage(present: 0, total: 0), 0)
    }

    @MainActor
    func testStudentCanBeCreatedEditedAndDeletedWithRelatedRecords() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)
        let student = try DataService.saveStudent(
            fullName: "Ari Shah",
            rollID: "A-1",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )
        try AttendanceService.mark(student: student, date: .now, status: .present, in: context)
        try DataService.addNote(
            to: student,
            title: "Great work",
            description: "Contributed to the discussion.",
            category: .participation,
            in: context
        )

        student.updatedAt = .distantPast
        try context.save()
        try DataService.saveStudent(
            student,
            fullName: student.fullName,
            rollID: student.rollID,
            subjectGroup: student.subjectGroup,
            enrollmentDate: student.enrollmentDate,
            academicNotes: student.academicNotes,
            in: context
        )
        XCTAssertGreaterThan(student.updatedAt, .distantPast)

        try DataService.saveStudent(
            student,
            fullName: "Ari Patel",
            rollID: "A-2",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )
        XCTAssertEqual(student.fullName, "Ari Patel")
        XCTAssertEqual(student.rollID, "A-2")
        XCTAssertEqual(try DataService.fetchStudents(in: context).count, 1)
        XCTAssertEqual(try DataService.fetchAttendanceRecords(for: student, in: context).count, 1)
        XCTAssertEqual(try DataService.fetchNotes(for: student, in: context).first?.description, "Contributed to the discussion.")

        try DataService.deleteStudent(student, in: context)
        XCTAssertTrue(try context.fetch(FetchDescriptor<Student>()).isEmpty)
        XCTAssertTrue(try context.fetch(FetchDescriptor<AttendanceRecord>()).isEmpty)
        XCTAssertTrue(try context.fetch(FetchDescriptor<StudentNote>()).isEmpty)
    }

    @MainActor
    func testNotesAndAttendanceCanBeUpdatedFetchedAndDeleted() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)
        let student = try DataService.saveStudent(
            fullName: "Ari Shah",
            rollID: "A-1",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )
        let otherStudent = try DataService.saveStudent(
            fullName: "Riya Patel",
            rollID: "A-2",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )
        let note = try DataService.addNote(
            to: student,
            title: "Initial note",
            description: "Initial description",
            category: .general,
            in: context
        )
        try DataService.updateNote(
            note,
            title: "Updated note",
            description: "Updated description",
            category: .improvement,
            student: otherStudent,
            createdAt: Date(timeIntervalSince1970: 1_700_000_000),
            in: context
        )
        XCTAssertEqual(try DataService.fetchNotes(for: otherStudent, in: context).first?.category, "Improvement")
        XCTAssertEqual(note.student?.id, otherStudent.id)
        XCTAssertEqual(note.createdAt, Date(timeIntervalSince1970: 1_700_000_000))
        XCTAssertEqual(try context.fetch(FetchDescriptor<StudentNote>()).count, 1)

        try AttendanceService.mark(student: student, date: .now, status: .present, in: context)
        let record = try XCTUnwrap(DataService.fetchAttendanceRecords(for: student, in: context).first)
        try AttendanceService.updateRemarks(for: record, remarks: "Arrived on time", in: context)
        XCTAssertEqual(record.remarks, "Arrived on time")
        try AttendanceService.delete(record, in: context)
        try DataService.deleteNote(note, in: context)

        XCTAssertTrue(try DataService.fetchAttendanceRecords(for: student, in: context).isEmpty)
        XCTAssertTrue(try DataService.fetchNotes(for: student, in: context).isEmpty)
    }

    func testStudentNoteViewModelValidatesRequiredFieldsAndPreselectsStudent() {
        let student = Student(fullName: "Ari Shah", rollID: "A-1", subjectGroup: "Science")
        let model = StudentNoteViewModel(student: student)
        XCTAssertEqual(model.selectedStudentID, student.id)

        let validation = StudentNoteViewModel.validateForm(
            title: "  ",
            description: "\n",
            studentID: nil
        )
        XCTAssertFalse(validation.isValid)
        XCTAssertNotNil(validation.errors[.title])
        XCTAssertNotNil(validation.errors[.student])
        XCTAssertNotNil(validation.errors[.description])
        XCTAssertTrue(StudentNoteViewModel.validateForm(
            title: "Participation",
            description: "Contributed to the discussion.",
            studentID: student.id
        ).isValid)
    }

    @MainActor
    func testStudentNoteViewModelSavesAndEditsTheExistingNote() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)
        let firstStudent = try DataService.saveStudent(
            fullName: "Ari Shah",
            rollID: "A-1",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )
        let secondStudent = try DataService.saveStudent(
            fullName: "Riya Patel",
            rollID: "A-2",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )
        let createdAt = Date(timeIntervalSince1970: 1_700_000_000)
        let addModel = StudentNoteViewModel(student: firstStudent)
        addModel.title = "Class discussion"
        addModel.noteDescription = "Shared an idea with the class."
        addModel.category = .participation
        addModel.createdAt = createdAt

        XCTAssertTrue(addModel.save(students: [firstStudent, secondStudent], in: context))
        let savedNote = try XCTUnwrap(DataService.fetchNotes(in: context).first)
        XCTAssertEqual(savedNote.student?.id, firstStudent.id)
        XCTAssertEqual(savedNote.category, StudentNoteCategory.participation.rawValue)
        XCTAssertEqual(savedNote.createdAt, createdAt)

        let editModel = StudentNoteViewModel(note: savedNote)
        editModel.title = "Updated discussion"
        editModel.selectedStudentID = secondStudent.id
        editModel.createdAt = createdAt.addingTimeInterval(86_400)
        XCTAssertTrue(editModel.save(students: [firstStudent, secondStudent], in: context))

        let savedNotes = try DataService.fetchNotes(in: context)
        XCTAssertEqual(savedNotes.count, 1)
        XCTAssertEqual(savedNotes.first?.id, savedNote.id)
        XCTAssertEqual(savedNote.student?.id, secondStudent.id)
        XCTAssertEqual(savedNote.title, "Updated discussion")
        XCTAssertEqual(savedNote.createdAt, createdAt.addingTimeInterval(86_400))
    }

    func testStudentNoteViewModelSearchesAndFiltersNewestFirst() {
        let ari = Student(fullName: "Ari Shah", rollID: "A-1", subjectGroup: "Science")
        let riya = Student(fullName: "Riya Patel", rollID: "A-2", subjectGroup: "Science")
        let oldest = StudentNote(
            student: ari,
            title: "Class participation",
            description: "Shared an idea.",
            category: .participation,
            createdAt: Date(timeIntervalSince1970: 1_700_000_000)
        )
        let newest = StudentNote(
            student: ari,
            title: "Improved work",
            description: "Completed extra practice.",
            category: .improvement,
            createdAt: Date(timeIntervalSince1970: 1_800_000_000)
        )
        let otherStudentNote = StudentNote(
            student: riya,
            title: "Class participation",
            description: "Helped a classmate.",
            category: .participation,
            createdAt: Date(timeIntervalSince1970: 1_750_000_000)
        )
        let model = StudentNoteViewModel()
        let notes = [oldest, newest, otherStudentNote]

        XCTAssertEqual(model.filteredNotes(notes).map(\.id), [newest.id, otherStudentNote.id, oldest.id])
        model.searchText = " ari "
        XCTAssertEqual(model.filteredNotes(notes).map(\.id), [newest.id, oldest.id])
        model.searchText = "improved"
        XCTAssertEqual(model.filteredNotes(notes).map(\.id), [newest.id])
        model.searchText = ""
        model.selectedCategory = .participation
        XCTAssertEqual(model.filteredNotes(notes).map(\.id), [otherStudentNote.id, oldest.id])
    }

    func testStudentSearchMatchesNameAndRollIDAndHonorsFilters() {
        let student = Student(fullName: "Ari Shah", rollID: "A-17", subjectGroup: "Science")

        XCTAssertTrue(StudentViewModel.matches(
            student, query: "ari", subjectGroup: "Science", status: nil, date: .now
        ))
        XCTAssertTrue(StudentViewModel.matches(
            student, query: "A-17", subjectGroup: nil, status: nil, date: .now
        ))
        XCTAssertFalse(StudentViewModel.matches(
            student, query: "", subjectGroup: "History", status: nil, date: .now
        ))
    }

    @MainActor
    func testStudentViewModelCombinesSearchGroupAndAttendanceFilters() throws {
        let container = try makeInMemoryContainer()
        let context = ModelContext(container)
        let present = try DataService.saveStudent(
            fullName: "Ari Shah",
            rollID: "A-17",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )
        let absent = try DataService.saveStudent(
            fullName: "Riya Patel",
            rollID: "A-18",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )
        let late = try DataService.saveStudent(
            fullName: "Mia Chen",
            rollID: "A-20",
            subjectGroup: "Science",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )
        let unmarked = try DataService.saveStudent(
            fullName: "Noah Kim",
            rollID: "A-19",
            subjectGroup: "English",
            enrollmentDate: .now,
            academicNotes: "",
            in: context
        )
        try AttendanceService.mark(student: present, date: .now, status: .present, in: context)
        try AttendanceService.mark(student: absent, date: .now, status: .absent, in: context)
        try AttendanceService.mark(student: late, date: .now, status: .late, in: context)

        XCTAssertTrue(StudentViewModel.matches(
            present,
            query: "  a-17 ",
            subjectGroup: nil,
            statusFilter: .all,
            date: .now
        ))
        XCTAssertTrue(StudentViewModel.matches(
            absent,
            query: "",
            subjectGroup: nil,
            statusFilter: .absent,
            date: .now
        ))
        XCTAssertTrue(StudentViewModel.matches(
            late,
            query: "",
            subjectGroup: nil,
            statusFilter: .late,
            date: .now
        ))

        let viewModel = StudentViewModel()
        viewModel.searchText = " ari "
        viewModel.selectedSubjectGroup = "science"
        viewModel.selectedStatus = .present
        XCTAssertEqual(viewModel.filteredStudents([present, absent, late, unmarked]).map(\.id), [present.id])

        viewModel.searchText = ""
        viewModel.selectedSubjectGroup = nil
        viewModel.selectedStatus = .notMarked
        XCTAssertEqual(viewModel.filteredStudents([present, absent, late, unmarked]).map(\.id), [unmarked.id])
        viewModel.clearFilters()
        XCTAssertFalse(viewModel.hasActiveFilters)
        XCTAssertEqual(viewModel.filteredStudents([present, absent, late, unmarked]).count, 4)
    }

    func testStudentFormValidationReportsEachRequiredField() {
        let result = StudentViewModel.validateForm(fullName: "123", rollID: "", subjectGroup: "\n")

        XCTAssertFalse(result.isValid)
        XCTAssertEqual(result.errors[.fullName], "Enter a valid student name.")
        XCTAssertNotNil(result.errors[.rollID])
        XCTAssertNotNil(result.errors[.subjectGroup])
        XCTAssertEqual(
            StudentViewModel.validateForm(fullName: " ", rollID: "A-17", subjectGroup: "Science").errors[.fullName],
            "Enter the student's full name."
        )
        XCTAssertTrue(StudentViewModel.validateForm(
            fullName: "Ari Shah",
            rollID: "A-17",
            subjectGroup: "Science"
        ).isValid)
    }

    @MainActor
    private func makeInMemoryContainer() throws -> ModelContainer {
        try ModelContainer(
            for: Student.self,
            AttendanceRecord.self,
            StudentNote.self,
            Certificate.self,
            CertificateAuditEntry.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }
}
