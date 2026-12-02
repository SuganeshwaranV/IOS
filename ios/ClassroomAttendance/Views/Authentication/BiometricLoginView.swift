import SwiftUI

struct BiometricLoginView: View {
    let availability: BiometricAvailability
    let isLoading: Bool
    let action: () -> Void

    var body: some View {
        Group {
            if availability.isAvailable {
                Button(action: action) {
                    HStack(spacing: 10) {
                        if isLoading {
                            ProgressView().tint(AppColors.accentLight)
                        } else {
                            Image(systemName: availability.symbol)
                                .font(.title3)
                        }
                        Text(isLoading ? "Authenticating…" : "Continue with \(availability.name)")
                            .font(.subheadline.weight(.semibold))
                    }
                    .foregroundStyle(AppColors.accentLight)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(AppColors.card, in: RoundedRectangle(cornerRadius: 13))
                    .overlay {
                        RoundedRectangle(cornerRadius: 13)
                            .stroke(AppColors.border, lineWidth: 1)
                    }
                }
                .disabled(isLoading)
                .accessibilityLabel("Sign in with \(availability.name)")
            } else {
                Label(
                    availability.unavailableMessage ?? "Biometric sign-in is unavailable. Use your password.",
                    systemImage: "lock.shield"
                )
                .font(.caption)
                .foregroundStyle(AppColors.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
