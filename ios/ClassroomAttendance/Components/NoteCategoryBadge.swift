import SwiftUI

struct NoteCategoryBadge: View {
    let category: String

    private var color: Color {
        guard let noteCategory = StudentNoteCategory(rawValue: category) else {
            return AppColors.secondaryText
        }
        switch noteCategory {
        case .academicProgress: return AppColors.accentLight
        case .participation: return AppColors.success
        case .behaviour: return AppColors.warning
        case .improvement: return AppColors.accent
        case .general: return AppColors.secondaryText
        }
    }

    var body: some View {
        Text(category)
            .font(.caption.weight(.semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(color.opacity(0.13), in: Capsule())
            .accessibilityLabel("Note category: \(category)")
    }
}
