import SwiftUI

struct SettingsRowView: View {
    let symbol: String
    let title: String
    var subtitle: String?
    var value: String?
    var tint: Color = AppColors.accentLight

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 38, height: 38)
                .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 11))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(AppColors.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Spacer(minLength: 8)

            if let value {
                Text(value)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AppColors.secondaryText)
                    .multilineTextAlignment(.trailing)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}
