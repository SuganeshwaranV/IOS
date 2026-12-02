import SwiftUI

struct AttendanceStatusBadge: View {
    let status: AttendanceStatus?

    var body: some View {
        Group {
            if let status {
                StatusBadge(status: status)
            } else {
                Label("Not marked", systemImage: "minus.circle")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppColors.secondaryText)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(AppColors.secondaryText.opacity(0.12), in: Capsule())
                    .accessibilityLabel("Attendance: Not marked")
            }
        }
    }
}
