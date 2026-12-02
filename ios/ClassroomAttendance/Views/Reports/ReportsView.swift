import SwiftData
import SwiftUI

struct ReportsView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Query(sort: \Student.fullName) private var students: [Student]
    @Query(sort: \AttendanceRecord.date) private var allRecords: [AttendanceRecord]
    @State private var viewModel = ReportsViewModel()
    @State private var exportedReportURL: URL?
    @State private var exportedSnapshot: ReportExportSnapshot?
    @State private var exportError: String?
    @State private var showingExportError = false
    @State private var isExporting = false

    private var selectedRecords: [AttendanceRecord] {
        viewModel.records(students: students, allRecords: allRecords)
    }

    private var summary: ReportSummary {
        ReportsViewModel.summary(students: students, records: selectedRecords)
    }

    private var dailySummaries: [DailyAttendanceSummary] {
        ReportsViewModel.dailySummaries(records: selectedRecords)
    }

    private var distribution: [ReportDistributionEntry] {
        ReportsViewModel.distribution(for: summary)
    }

    private var performance: [StudentAttendancePerformance] {
        ReportsViewModel.studentPerformance(students: students, records: selectedRecords)
    }

    private var currentExportSnapshot: ReportExportSnapshot {
        ReportExportSnapshot(
            summary: summary,
            range: viewModel.selectedRange,
            students: performance
        )
    }

    var body: some View {
        @Bindable var filters = viewModel

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ReportFilterView(
                    selectedPreset: $filters.selectedPreset,
                    customStartDate: $filters.customStartDate,
                    customEndDate: $filters.customEndDate,
                    selectedRange: viewModel.selectedRange,
                    validationMessage: viewModel.dateRangeError
                )

                if let dateRangeError = viewModel.dateRangeError {
                    ErrorMessageView(
                        title: "Invalid date range",
                        message: dateRangeError
                    )
                } else {
                    summaryCards
                    AttendanceChartView(
                        dailySummaries: dailySummaries,
                        distribution: distribution
                    )
                    studentPerformance
                    calculationDetails
                    exportSection
                }
            }
            .padding(18)
        }
        .navigationTitle("Reports")
        .navigationBarTitleDisplayMode(.inline)
        .appScreenBackground()
        .alert("Couldn't export report", isPresented: $showingExportError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(exportError ?? "The report could not be exported.")
        }
    }

    private var summaryCards: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ReportSummaryCard(
                title: "Enrolled students",
                value: "\(summary.totalEnrolledStudents)",
                detail: "All saved students",
                symbol: "person.2.fill",
                color: AppColors.accentLight
            )
            ReportSummaryCard(
                title: "Attendance entries",
                value: "\(summary.attendanceEntries)",
                detail: "Unique student-days",
                symbol: "calendar",
                color: AppColors.accent
            )
            ReportSummaryCard(
                title: "Present",
                value: "\(summary.presentRecords)",
                detail: "Recorded entries",
                symbol: "checkmark.circle.fill",
                color: AppColors.success
            )
            ReportSummaryCard(
                title: "Absent",
                value: "\(summary.absentRecords)",
                detail: "Recorded entries",
                symbol: "xmark.circle.fill",
                color: AppColors.error
            )
            ReportSummaryCard(
                title: "Late",
                value: "\(summary.lateRecords)",
                detail: "Recorded entries",
                symbol: "clock.fill",
                color: AppColors.warning
            )
            ReportSummaryCard(
                title: "Attendance rate",
                value: "\(summary.attendancePercentage)%",
                detail: "Present / recorded entries",
                symbol: "chart.line.uptrend.xyaxis",
                color: AppColors.accentLight
            )
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.18), value: summary)
    }

    private var studentPerformance: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Student performance")
                    .font(.headline)
                    .foregroundStyle(.white)
                Spacer()
                Text("Highest rate first")
                    .font(.caption)
                    .foregroundStyle(AppColors.secondaryText)
            }

            if performance.isEmpty {
                EmptyStateView(
                    symbol: "person.2",
                    title: "No enrolled students",
                    message: "Student attendance performance will appear here."
                )
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(performance) { student in
                        StudentPerformanceRow(performance: student)
                    }
                }
            }
        }
    }

    private var calculationDetails: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("How these metrics are calculated")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("Attendance entries count at most one record per student per calendar day. Present, absent, and late totals count those entries by status. Attendance rate is present entries divided by recorded entries, multiplied by 100; unmarked days are excluded. Each student's rate uses the same formula.")
                    .font(.caption)
                    .foregroundStyle(AppColors.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var exportSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            PrimaryButton(
                title: isExporting ? "Preparing report…" : "Export PDF report",
                symbol: "doc.richtext",
                isDisabled: isExporting,
                isLoading: isExporting
            ) {
                exportReport()
            }

            if let exportedReportURL, exportedSnapshot == currentExportSnapshot {
                ShareLink(
                    item: exportedReportURL,
                    preview: SharePreview(
                        "Classroom Attendance Report",
                        image: Image(systemName: "doc.richtext")
                    )
                ) {
                    Label("Preview and share PDF", systemImage: "square.and.arrow.up")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(13)
                        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 13))
                }
                .tint(AppColors.accentLight)
                .accessibilityLabel("Preview and share generated PDF report")
            }
        }
    }

    private func exportReport() {
        isExporting = true
        defer { isExporting = false }
        do {
            let snapshot = currentExportSnapshot
            exportedReportURL = try viewModel.exportReport(
                summary: snapshot.summary,
                range: snapshot.range,
                students: snapshot.students
            )
            exportedSnapshot = snapshot
            exportError = nil
        } catch {
            exportError = error.localizedDescription
            showingExportError = true
        }
    }
}

private struct ReportExportSnapshot: Equatable {
    let summary: ReportSummary
    let range: ReportDateRange
    let students: [StudentAttendancePerformance]
}

private struct StudentPerformanceRow: View {
    let performance: StudentAttendancePerformance

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(performance.studentName)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                        Text("Roll \(performance.rollID)")
                            .font(.caption)
                            .foregroundStyle(AppColors.secondaryText)
                    }
                    Spacer()
                    Text("\(performance.attendancePercentage)%")
                        .font(.title3.bold())
                        .foregroundStyle(AppColors.accentLight)
                        .accessibilityLabel("Attendance rate \(performance.attendancePercentage) percent")
                }

                HStack(spacing: 12) {
                    performanceCount("Present", performance.presentDays, AppColors.success)
                    performanceCount("Absent", performance.absentDays, AppColors.error)
                    performanceCount("Late", performance.lateDays, AppColors.warning)
                    Spacer(minLength: 0)
                    Text("\(performance.recordedDays) recorded")
                        .font(.caption2)
                        .foregroundStyle(AppColors.secondaryText)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func performanceCount(_ title: String, _ count: Int, _ color: Color) -> some View {
        HStack(spacing: 4) {
            Text(title)
                .foregroundStyle(AppColors.secondaryText)
            Text("\(count)")
                .foregroundStyle(color)
                .fontWeight(.semibold)
        }
        .font(.caption)
        .accessibilityLabel("\(title): \(count)")
    }
}
