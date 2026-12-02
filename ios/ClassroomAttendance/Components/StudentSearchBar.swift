import SwiftUI

struct StudentSearchBar: View {
    @Binding var text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppColors.secondaryText)
            TextField("Search name or roll ID", text: $text)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .accessibilityLabel("Search students by name or roll ID")

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppColors.secondaryText)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear student search")
            }
        }
        .padding(12)
        .background(AppColors.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
