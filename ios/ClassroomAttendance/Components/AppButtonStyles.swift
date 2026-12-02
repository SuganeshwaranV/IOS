import SwiftUI

private struct AppButtonPressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let background: Color
    let foreground: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(foreground)
            .background(background, in: RoundedRectangle(cornerRadius: AppSpacing.controlCornerRadius))
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

struct PrimaryButton: View {
    let title: String
    var symbol: String? = nil
    var isDisabled = false
    var isLoading = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.small) {
                if isLoading {
                    ProgressView().tint(.white)
                } else if let symbol {
                    Image(systemName: symbol)
                }
                Text(title)
                    .font(AppTypography.headline)
            }
            .frame(maxWidth: .infinity, minHeight: AppSpacing.controlHeight)
        }
        .buttonStyle(AppButtonPressStyle(
            background: isDisabled ? AppColors.secondaryText.opacity(0.3) : AppColors.accent,
            foreground: .white
        ))
        .disabled(isDisabled)
        .accessibilityAddTraits(.isButton)
    }
}

struct SecondaryButton: View {
    let title: String
    var symbol: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.small) {
                if let symbol {
                    Image(systemName: symbol)
                }
                Text(title)
                    .font(AppTypography.headline)
            }
            .frame(maxWidth: .infinity, minHeight: AppSpacing.controlHeight)
        }
        .buttonStyle(AppButtonPressStyle(background: AppColors.secondaryBackground, foreground: AppColors.accentLight))
    }
}
