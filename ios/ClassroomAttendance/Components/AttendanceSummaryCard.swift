import SwiftUI

struct AttendanceSummaryCard: View {
    let summary: DashboardStats

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Daily summary")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Spacer()
                    Text("\(summary.totalStudents) students")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppColors.secondaryText)
                }

                LazyVGrid(columns: columns, spacing: 12) {
                    SummaryMetric(title: "Present", value: summary.present, symbol: "checkmark.circle.fill", color: AppColors.success)
                    SummaryMetric(title: "Absent", value: summary.absent, symbol: "xmark.circle.fill", color: AppColors.error)
                    SummaryMetric(title: "Late", value: summary.late, symbol: "clock.fill", color: AppColors.warning)
                    SummaryMetric(title: "Not marked", value: summary.unmarked, symbol: "minus.circle.fill", color: AppColors.secondaryText)
                }
            }
        }
    }
}

private struct SummaryMetric: View {
    let title: String
    let value: Int
    let symbol: String
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
                .foregroundStyle(color)
            Text(title)
                .font(.caption)
                .foregroundStyle(AppColors.secondaryText)
            Spacer(minLength: 0)
            Text("\(value)")
                .font(.headline)
                .foregroundStyle(color)
        }
        .padding(10)
        .background(AppColors.secondaryBackground, in: RoundedRectangle(cornerRadius: 12))
    }
}
