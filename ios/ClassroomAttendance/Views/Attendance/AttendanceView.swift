import SwiftData
import SwiftUI

struct AttendanceView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Student.fullName) private var students: [Student]
    @Query private var allAttendanceRecords: [AttendanceRecord]
    @State private var viewModel = AttendanceViewModel()

    private var selectedDayRecords: [AttendanceRecord] {
        AttendanceViewModel.recordsOnDate(
            allAttendanceRecords,
            date: viewModel.selectedDate,
            studentIDs: Set(students.map(\.id))
        )
    }

    private var statusesByStudent: [UUID: AttendanceStatus] {
        AttendanceViewModel.statusesByStudent(from: selectedDayRecords)
    }

    private var summary: DashboardStats {
        AttendanceViewModel.statistics(
            totalStudents: students.count,
            statuses: selectedDayRecords.map(\.status)
        )
    }

    var body: some View {
        @Bindable var attendance = viewModel

        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Mark attendance")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    Text("Choose a date, then mark or update each student's status.")
                        .font(.subheadline)
                        .foregroundStyle(AppColors.secondaryText)
                }

                DatePicker(
                    "Attendance date",
                    selection: $attendance.selectedDate,
                    in: ...Date.now,
                    displayedComponents: .date
                )
                .datePickerStyle(.compact)
                .tint(AppColors.accentLight)
                .padding(14)
                .background(AppColors.card, in: RoundedRectangle(cornerRadius: 14))

                if viewModel.isSaving {
                    ProgressView("Saving attendance...")
                        .tint(AppColors.accentLight)
                        .font(.caption)
                }

                if viewModel.isLoading || (!viewModel.hasLoaded && viewModel.loadingError == nil) {
                    loadingState
                } else if let loadingError = viewModel.loadingError, !viewModel.hasLoaded {
                    errorState(message: loadingError)
                } else {
                    AttendanceSummaryCard(summary: summary)
                    if students.isEmpty {
                        EmptyStateView(
                            symbol: "person.2",
                            title: "No students to mark",
                            message: "Add students to your roster before taking attendance."
                        )
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(students) { student in
                                AttendanceStudentRow(
                                    student: student,
                                    status: statusesByStudent[student.id],
                                    isSaving: viewModel.isSaving
                                ) { status in
                                    Task {
                                        await viewModel.mark(status, for: student, in: modelContext)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .padding(18)
        }
        .task {
            await viewModel.load(in: modelContext)
        }
        .navigationTitle("Attendance")
        .navigationBarTitleDisplayMode(.inline)
        .appScreenBackground()
        .alert(
            viewModel.feedback?.title ?? "Attendance",
            isPresented: Binding(
                get: { viewModel.feedback != nil },
                set: { if !$0 { viewModel.clearFeedback() } }
            )
        ) {
            Button("OK", role: .cancel) {
                viewModel.clearFeedback()
            }
        } message: {
            Text(viewModel.feedback?.message ?? "")
        }
    }

    private var loadingState: some View {
        VStack(spacing: 10) {
            ProgressView()
                .tint(AppColors.accentLight)
            Text("Loading attendance records...")
                .font(.subheadline)
                .foregroundStyle(AppColors.secondaryText)
        }
        .frame(maxWidth: .infinity, minHeight: 180)
    }

    private func errorState(message: String) -> some View {
        VStack(spacing: 12) {
            EmptyStateView(
                symbol: "exclamationmark.triangle",
                title: "Attendance unavailable",
                message: message
            )
            Button("Try again") {
                Task {
                    await viewModel.load(in: modelContext)
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(AppColors.accent)
        }
        .frame(maxWidth: .infinity, minHeight: 180)
    }
}
