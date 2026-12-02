import SwiftUI

struct AttendanceHistoryView: View {
    let student: Student
    @State private var throughDate = Date.now

    private var records: [AttendanceRecord] {
        AttendanceViewModel.historyRecords(student.attendanceRecords, through: throughDate)
    }

    private var statistics: DashboardStats {
        AttendanceViewModel.historyStatistics(records: records)
    }

    var body: some View {
        List {
            Section {
                DatePicker(
                    "Show through",
                    selection: $throughDate,
                    in: ...Date.now,
                    displayedComponents: .date
                )
                .tint(AppColors.accentLight)

                HStack(spacing: 8) {
                    HistoryMetric(title: "Present", value: statistics.present, color: AppColors.success)
                    HistoryMetric(title: "Absent", value: statistics.absent, color: AppColors.error)
                    HistoryMetric(title: "Late", value: statistics.late, color: AppColors.warning)
                    HistoryMetric(
                        title: "Rate",
                        value: statistics.attendancePercentage,
                        suffix: "%",
                        color: AppColors.accentLight
                    )
                }
                .padding(.vertical, 6)
            } header: {
                Text(student.fullName)
            }
            .listRowBackground(AppColors.card)

            Section("Attendance records") {
                if records.isEmpty {
                    EmptyStateView(
                        symbol: "calendar",
                        title: "No records",
                        message: "Attendance records up to this date will appear here."
                    )
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(records) { record in
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(record.date.formatted(date: .complete, time: .omitted))
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.white)
                                if let remarks = record.remarks, !remarks.isEmpty {
                                    Text(remarks)
                                        .font(.caption)
                                        .foregroundStyle(AppColors.secondaryText)
                                }
                            }
                            Spacer()
                            AttendanceStatusBadge(status: record.status)
                        }
                        .listRowBackground(AppColors.card)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppColors.background)
        .navigationTitle("Attendance history")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct HistoryMetric: View {
    let title: String
    let value: Int
    var suffix = ""
    let color: Color

    var body: some View {
        VStack(spacing: 3) {
            Text("\(value)\(suffix)")
                .font(.headline)
                .foregroundStyle(color)
            Text(title)
                .font(.caption2)
                .foregroundStyle(AppColors.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }
}
