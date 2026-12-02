import SwiftUI

struct StatusBadge: View {
    let status: AttendanceStatus

    var body: some View {
        Label(status.rawValue, systemImage: status.symbol)
            .font(AppTypography.caption.weight(.semibold))
            .foregroundStyle(status.color)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(status.color.opacity(0.12), in: Capsule())
            .accessibilityLabel("Attendance: \(status.rawValue)")
    }
}

struct EmptyStateView: View {
    let symbol: String
    let title: String
    let message: String

    var body: some View {
        ContentUnavailableView(
            title,
            systemImage: symbol,
            description: Text(message).font(AppTypography.subheadline)
        )
            .foregroundStyle(AppColors.secondaryText)
            .padding(.vertical, AppSpacing.large)
    }
}

struct LoadingView: View {
    let title: String

    var body: some View {
        VStack(spacing: AppSpacing.medium) {
            ProgressView()
                .tint(AppColors.accentLight)
            Text(title)
                .font(AppTypography.subheadline)
                .foregroundStyle(AppColors.secondaryText)
        }
        .frame(maxWidth: .infinity, minHeight: 180)
        .accessibilityElement(children: .combine)
    }
}

struct ErrorMessageView: View {
    let title: String
    let message: String

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: AppSpacing.small) {
                Label(title, systemImage: "exclamationmark.triangle.fill")
                    .font(AppTypography.headline)
                    .foregroundStyle(AppColors.error)
                Text(message)
                    .font(AppTypography.subheadline)
                    .foregroundStyle(AppColors.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

extension View {
    func appScreenBackground() -> some View {
        background(AppColors.background.ignoresSafeArea())
    }
}
