import SwiftUI

struct AttendanceStudentRow: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let student: Student
    let status: AttendanceStatus?
    let isSaving: Bool
    let onSelect: (AttendanceStatus) -> Void

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 13) {
                HStack(spacing: 11) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 42))
                        .foregroundStyle(AppColors.accentLight)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(student.fullName)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                        Text("Roll \(student.rollID) · \(student.subjectGroup)")
                            .font(.caption)
                            .foregroundStyle(AppColors.secondaryText)
                    }
                    Spacer(minLength: 4)
                    AttendanceStatusBadge(status: status)
                }

                HStack(spacing: 8) {
                    ForEach(AttendanceStatus.allCases) { attendanceStatus in
                        statusButton(for: attendanceStatus)
                    }
                }
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.18), value: status)
    }

    private func statusButton(for attendanceStatus: AttendanceStatus) -> some View {
        let isSelected = status == attendanceStatus

        return Button {
            onSelect(attendanceStatus)
        } label: {
            Label(attendanceStatus.rawValue, systemImage: attendanceStatus.symbol)
                .font(.caption.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 40)
                .foregroundStyle(isSelected ? AppColors.background : attendanceStatus.color)
                .background(
                    isSelected ? attendanceStatus.color : attendanceStatus.color.opacity(0.12),
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                )
        }
        .buttonStyle(.plain)
        .disabled(isSaving)
        .accessibilityLabel("Mark \(student.fullName) \(attendanceStatus.rawValue)")
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
