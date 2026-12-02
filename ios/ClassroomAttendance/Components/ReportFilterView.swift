import SwiftUI

struct ReportFilterView: View {
    @Binding var selectedPreset: ReportDateRangePreset
    @Binding var customStartDate: Date
    @Binding var customEndDate: Date

    let selectedRange: ReportDateRange
    let validationMessage: String?

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("Date range", systemImage: "calendar")
                    .font(.headline)
                    .foregroundStyle(.white)

                Picker("Date range", selection: $selectedPreset) {
                    ForEach(ReportDateRangePreset.allCases) { preset in
                        Text(preset.rawValue).tag(preset)
                    }
                }
                .pickerStyle(.menu)
                .tint(AppColors.accentLight)
                .accessibilityLabel("Report date range")

                if selectedPreset == .custom {
                    DatePicker("Start date", selection: $customStartDate, displayedComponents: .date)
                        .tint(AppColors.accentLight)
                    DatePicker("End date", selection: $customEndDate, displayedComponents: .date)
                        .tint(AppColors.accentLight)
                    if let validationMessage {
                        Label(validationMessage, systemImage: "exclamationmark.triangle")
                            .font(.caption)
                            .foregroundStyle(AppColors.error)
                            .accessibilityAddTraits(.isStaticText)
                    }
                } else {
                    Text(selectedRange.label)
                        .font(.subheadline)
                        .foregroundStyle(AppColors.secondaryText)
                }
            }
        }
    }
}
