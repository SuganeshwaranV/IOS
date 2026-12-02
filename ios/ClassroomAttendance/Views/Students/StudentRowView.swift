import SwiftUI

struct StudentRowView: View {
    let student: Student
    let date: Date

    var body: some View {
        NavigationLink {
            StudentDetailView(student: student)
        } label: {
            StudentCard(
                student: student,
                attendanceStatus: StudentViewModel.attendanceStatus(for: student, on: date)
            )
        }
        .buttonStyle(.plain)
    }
}
