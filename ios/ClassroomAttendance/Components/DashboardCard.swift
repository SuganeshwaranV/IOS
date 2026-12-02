import SwiftUI

struct DashboardCard: View {
    let title: String
    let value: String
    let symbol: String
    let color: Color

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 11) {
                Image(systemName: symbol)
                    .font(.headline)
                    .foregroundStyle(color)
                Text(value)
                    .font(.title.bold())
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
                Text(title)
                    .font(.caption)
                    .foregroundStyle(AppColors.secondaryText)
            }
            .frame(maxWidth: .infinity, minHeight: 88, alignment: .leading)
        }
    }
}
