import SwiftUI

extension AttendanceStatus {
    var color: Color {
        switch self {
        case .present: return AppColors.success
        case .absent: return AppColors.error
        case .late: return AppColors.warning
        }
    }

    var symbol: String {
        switch self {
        case .present: return "checkmark.circle.fill"
        case .absent: return "xmark.circle.fill"
        case .late: return "clock.fill"
        }
    }
}
