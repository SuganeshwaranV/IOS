import SwiftData
import SwiftUI

struct StudentDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let student: Student

    @State private var showingDeleteConfirmation = false
    @State private var showingNoteForm = false
    @State private var deletionError: String?

    private var stats: DashboardStats {
        StudentViewModel.attendanceStatistics(for: student)
    }

    private var recentAttendance: [AttendanceRecord] {
        StudentViewModel.recentAttendanceRecords(for: student)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                profileCard
                attendanceOverview
                studentActions
                attendanceHistorySummary
                academicNotes
                studentNotes

                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    Label("Delete \(student.fullName)", systemImage: "trash")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(14)
                }
                .accessibilityHint("Deletes this student and their attendance history and notes")
            }
            .padding(18)
        }
        .navigationTitle("Student profile")
        .navigationBarTitleDisplayMode(.inline)
        .appScreenBackground()
        .sheet(isPresented: $showingNoteForm) {
            NavigationStack {
                AddStudentNoteView(student: student)
            }
        }
        .confirmationDialog(
            "Delete \(student.fullName)?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete student and records", role: .destructive) {
                deleteStudent()
            }
        } message: {
            Text("This permanently removes \(student.fullName), their attendance history, and notes.")
        }
        .alert("Couldn't delete student", isPresented: Binding(
            get: { deletionError != nil },
            set: { if !$0 { deletionError = nil } }
        )) {
            Button("OK", role: .cancel) { deletionError = nil }
        } message: {
            Text(deletionError ?? "")
        }
    }

    private var profileCard: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 14) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 58))
                        .foregroundStyle(AppColors.accentLight)
                    VStack(alignment: .leading, spacing: 5) {
                        Text(student.fullName)
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                        Text("Roll \(student.rollID) · \(student.subjectGroup)")
                            .font(.subheadline)
                            .foregroundStyle(AppColors.secondaryText)
                    }
                }
                Divider().overlay(AppColors.border)
                LabeledContent(
                    "Enrollment date",
                    value: student.enrollmentDate.formatted(date: .abbreviated, time: .omitted)
                )
                .font(.subheadline)
            }
        }
    }

    private var attendanceOverview: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("Attendance overview")
                    .font(.headline)
                    .foregroundStyle(.white)
                HStack {
                    AttendanceCount(title: "Present", count: stats.present, color: AppColors.success)
                    AttendanceCount(title: "Absent", count: stats.absent, color: AppColors.error)
                    AttendanceCount(title: "Late", count: stats.late, color: AppColors.warning)
                    AttendanceCount(
                        title: "Rate",
                        count: stats.attendancePercentage,
                        suffix: "%",
                        color: AppColors.accentLight
                    )
                }
                Text("\(student.attendanceRecords.count) attendance record\(student.attendanceRecords.count == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(AppColors.secondaryText)
            }
        }
    }

    private var studentActions: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                NavigationLink {
                    EditStudentView(student: student)
                } label: {
                    Label("Edit student", systemImage: "pencil")
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 12))
                }
                Button {
                    showingNoteForm = true
                } label: {
                    Label("Add note", systemImage: "note.text.badge.plus")
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .font(.subheadline.weight(.semibold))
            .tint(AppColors.accentLight)

            NavigationLink {
                AttendanceView()
            } label: {
                Label("Mark attendance", systemImage: "checkmark.circle")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(15)
                    .background(AppColors.card, in: RoundedRectangle(cornerRadius: 14))
            }
            .tint(.white)
        }
    }

    private var attendanceHistorySummary: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Attendance history")
                    .font(.headline)
                    .foregroundStyle(.white)
                Spacer()
                NavigationLink("View all") {
                    AttendanceHistoryView(student: student)
                }
                .font(.caption.weight(.semibold))
                .tint(AppColors.accentLight)
            }

            if recentAttendance.isEmpty {
                AppCard {
                    Text("No attendance records yet.")
                        .font(.subheadline)
                        .foregroundStyle(AppColors.secondaryText)
                }
            } else {
                ForEach(recentAttendance) { record in
                    AppCard {
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(record.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.white)
                                if let remarks = record.remarks, !remarks.isEmpty {
                                    Text(remarks)
                                        .font(.caption)
                                        .foregroundStyle(AppColors.secondaryText)
                                        .lineLimit(2)
                                }
                            }
                            Spacer()
                            StatusBadge(status: record.status)
                        }
                    }
                }
            }
        }
    }

    private var academicNotes: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Academic notes")
                .font(.headline)
                .foregroundStyle(.white)
            AppCard {
                Text(student.academicNotes.isEmpty ? "No academic notes added." : student.academicNotes)
                    .font(.subheadline)
                    .foregroundStyle(student.academicNotes.isEmpty ? AppColors.secondaryText : .white)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var studentNotes: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Student notes")
                    .font(.headline)
                    .foregroundStyle(.white)
                Spacer()
                NavigationLink("View all") {
                    StudentNotesView(student: student)
                }
                .font(.caption.weight(.semibold))
                .tint(AppColors.accentLight)
            }

            ForEach(StudentNoteCategory.allCases) { category in
                VStack(alignment: .leading, spacing: 8) {
                    Text(sectionTitle(for: category))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.secondaryText)

                    let categoryNotes = StudentNoteViewModel.notes(student.notes, in: category)
                    if categoryNotes.isEmpty {
                        AppCard {
                            Text("No notes in this category yet.")
                                .font(.subheadline)
                                .foregroundStyle(AppColors.secondaryText)
                        }
                    } else {
                        ForEach(categoryNotes) { note in
                            NavigationLink {
                                StudentNoteDetailView(note: note)
                            } label: {
                                StudentNoteCard(note: note, showsStudent: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private func sectionTitle(for category: StudentNoteCategory) -> String {
        switch category {
        case .academicProgress: return "Recent academic notes"
        case .participation: return "Recent participation notes"
        case .behaviour: return "Behaviour observations"
        case .improvement: return "Improvement notes"
        case .general: return "General observations"
        }
    }

    private func deleteStudent() {
        do {
            try DataService.deleteStudent(student, in: modelContext)
            dismiss()
        } catch {
            deletionError = error.localizedDescription
        }
    }
}

private struct AttendanceCount: View {
    let title: String
    let count: Int
    var suffix = ""
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text("\(count)\(suffix)")
                .font(.title3.bold())
                .foregroundStyle(color)
            Text(title)
                .font(.caption2)
                .foregroundStyle(AppColors.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }
}
