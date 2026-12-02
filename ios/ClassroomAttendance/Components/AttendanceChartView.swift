import Charts
import SwiftUI

struct AttendanceChartView: View {
    let dailySummaries: [DailyAttendanceSummary]
    let distribution: [ReportDistributionEntry]

    private var hasRecords: Bool {
        dailySummaries.contains { $0.present + $0.absent + $0.late > 0 }
    }

    private var maxDailyCount: Int {
        max(
            dailySummaries.map { $0.present + $0.absent + $0.late }.max() ?? 0,
            1
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ChartSection(title: "Daily attendance") {
                if hasRecords {
                    Chart {
                        ForEach(dailySummaries) { day in
                            BarMark(
                                x: .value("Date", day.date, unit: .day),
                                y: .value("Present", day.present),
                                stacking: .standard
                            )
                            .foregroundStyle(by: .value("Status", AttendanceStatus.present.rawValue))
                            BarMark(
                                x: .value("Date", day.date, unit: .day),
                                y: .value("Absent", day.absent),
                                stacking: .standard
                            )
                            .foregroundStyle(by: .value("Status", AttendanceStatus.absent.rawValue))
                            BarMark(
                                x: .value("Date", day.date, unit: .day),
                                y: .value("Late", day.late),
                                stacking: .standard
                            )
                            .foregroundStyle(by: .value("Status", AttendanceStatus.late.rawValue))
                        }
                    }
                    .chartForegroundStyleScale([
                        AttendanceStatus.present.rawValue: AppColors.success,
                        AttendanceStatus.absent.rawValue: AppColors.error,
                        AttendanceStatus.late.rawValue: AppColors.warning
                    ])
                    .chartLegend(position: .bottom, spacing: 12)
                    .chartYScale(domain: 0...maxDailyCount)
                    .chartXAxis {
                        AxisMarks(values: .automatic(desiredCount: 5)) { value in
                            AxisGridLine()
                            AxisTick()
                            AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                        }
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading, values: .automatic(desiredCount: 4))
                    }
                    .frame(height: 230)
                    .accessibilityLabel("Daily present, absent, and late attendance counts")
                } else {
                    chartEmptyState
                }
            }

            ChartSection(title: "Attendance distribution") {
                if hasRecords {
                    Chart(distribution.filter { $0.count > 0 }) { entry in
                        SectorMark(
                            angle: .value("Attendance entries", entry.count),
                            innerRadius: .ratio(0.58),
                            angularInset: 2
                        )
                        .foregroundStyle(by: .value("Status", entry.status.rawValue))
                        .annotation(position: .overlay) {
                            Text("\(entry.count)")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                        }
                    }
                    .chartForegroundStyleScale([
                        AttendanceStatus.present.rawValue: AppColors.success,
                        AttendanceStatus.absent.rawValue: AppColors.error,
                        AttendanceStatus.late.rawValue: AppColors.warning
                    ])
                    .chartLegend(position: .bottom, spacing: 12)
                    .frame(height: 220)
                    .accessibilityLabel("Distribution of present, absent, and late attendance records")
                } else {
                    chartEmptyState
                }
            }

            ChartSection(title: "Attendance trend") {
                if hasRecords {
                    Chart(dailySummaries) { day in
                        LineMark(
                            x: .value("Date", day.date, unit: .day),
                            y: .value("Attendance percentage", day.attendancePercentage)
                        )
                        .foregroundStyle(AppColors.accentLight)
                        .interpolationMethod(.catmullRom)

                        PointMark(
                            x: .value("Date", day.date, unit: .day),
                            y: .value("Attendance percentage", day.attendancePercentage)
                        )
                        .foregroundStyle(AppColors.accentLight)
                    }
                    .chartYScale(domain: 0...100)
                    .chartXAxis {
                        AxisMarks(values: .automatic(desiredCount: 5)) { value in
                            AxisGridLine()
                            AxisTick()
                            AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                        }
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading, values: .automatic(desiredCount: 5)) { value in
                            AxisGridLine()
                            AxisTick()
                            AxisValueLabel {
                                if let percentage = value.as(Int.self) {
                                    Text("\(percentage)%")
                                }
                            }
                        }
                    }
                    .frame(height: 210)
                    .accessibilityLabel("Daily attendance percentage trend")
                } else {
                    chartEmptyState
                }
            }
        }
    }

    private var chartEmptyState: some View {
        EmptyStateView(
            symbol: "chart.bar",
            title: "No chart data",
            message: "Attendance records in this date range will appear here."
        )
        .frame(maxWidth: .infinity, minHeight: 150)
    }
}

private struct ChartSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
            AppCard {
                content
            }
        }
    }
}
