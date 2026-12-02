import SwiftUI

struct StudentCard: View {
    let student: Student
    let attendanceStatus: AttendanceStatus?

    var body: some View {
        AppCard {
            HStack(spacing: 12) {
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 42))
                    .foregroundStyle(AppColors.accentLight)

                VStack(alignment: .leading, spacing: 5) {
                    Text(student.fullName)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text("Roll \(student.rollID)")
                        .font(.caption)
                        .foregroundStyle(AppColors.secondaryText)
                    Text(student.subjectGroup)
                        .font(.caption)
                        .foregroundStyle(AppColors.secondaryText)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)
                AttendanceStatusBadge(status: attendanceStatus)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
