import SwiftData
import SwiftUI

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = DashboardViewModel()

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            Group {
                if !viewModel.hasLoaded, viewModel.isLoading {
                    loadingState
                } else if !viewModel.hasLoaded, let errorMessage = viewModel.errorMessage {
                    errorState(message: errorMessage)
                } else {
                    dashboardContent
                }
            }
            .padding(20)
        }
        .refreshable {
            await viewModel.refresh(in: modelContext)
        }
        .onAppear {
            Task {
                await viewModel.refresh(in: modelContext)
            }
        }
        .navigationTitle("Classroom")
        .navigationBarTitleDisplayMode(.inline)
        .appScreenBackground()
    }

    private var dashboardContent: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 5) {
                Text(viewModel.greeting)
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                Text("Welcome back, Educator")
                    .font(.headline)
                    .foregroundStyle(AppColors.secondaryText)
                Text(Date.now.formatted(date: .complete, time: .omitted))
                    .font(.subheadline)
                    .foregroundStyle(AppColors.secondaryText)
            }
            .padding(.bottom, 2)

            if let errorMessage = viewModel.errorMessage {
                refreshError(message: errorMessage)
            }

            LazyVGrid(columns: columns, spacing: 12) {
                DashboardCard(
                    title: "Enrolled students",
                    value: "\(viewModel.todayStats.totalStudents)",
                    symbol: "person.2.fill",
                    color: AppColors.accentLight
                )
                DashboardCard(
                    title: "Present",
                    value: "\(viewModel.todayStats.present)",
                    symbol: "checkmark.circle.fill",
                    color: AppColors.success
                )
                DashboardCard(
                    title: "Absent",
                    value: "\(viewModel.todayStats.absent)",
                    symbol: "xmark.circle.fill",
                    color: AppColors.error
                )
                DashboardCard(
                    title: "Late",
                    value: "\(viewModel.todayStats.late)",
                    symbol: "clock.fill",
                    color: AppColors.warning
                )
                DashboardCard(
                    title: "Not marked",
                    value: "\(viewModel.todayStats.unmarked)",
                    symbol: "questionmark.circle.fill",
                    color: AppColors.secondaryText
                )
            }

            attendanceOverview

            if viewModel.students.isEmpty {
                EmptyStateView(
                    symbol: "person.2",
                    title: "No students enrolled",
                    message: "Add students to your roster to start tracking attendance."
                )
            }

            quickActions
            recentNotes
        }
    }

    private var attendanceOverview: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Today's attendance")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text("\(viewModel.markedTodayCount) of \(viewModel.todayStats.totalStudents) marked | \(viewModel.todayStats.unmarked) not marked")
                            .font(.caption)
                            .foregroundStyle(AppColors.secondaryText)
                    }
                    Spacer()
                    Text("\(viewModel.todayStats.attendancePercentage)%")
                        .font(.title2.bold())
                        .foregroundStyle(AppColors.accentLight)
                }
                ProgressView(value: Double(viewModel.todayStats.attendancePercentage), total: 100)
                    .tint(AppColors.accent)
                    .accessibilityLabel("Attendance percentage")
            }
        }
    }

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick actions")
                .font(.headline)
                .foregroundStyle(.white)
            LazyVGrid(columns: columns, spacing: 12) {
                QuickAction(title: "Add student", symbol: "person.badge.plus") {
                    AddStudentView()
                }
                QuickAction(title: "Mark attendance", symbol: "checkmark.circle") {
                    AttendanceView()
                }
                QuickAction(title: "View students", symbol: "person.2") {
                    StudentListView()
                }
                QuickAction(title: "View notes", symbol: "note.text") {
                    StudentNotesView()
                }
                QuickAction(title: "View reports", symbol: "chart.bar") {
                    ReportsView()
                }
            }
        }
    }

    private var recentNotes: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent notes")
                .font(.headline)
                .foregroundStyle(.white)

            if viewModel.recentNotes.isEmpty {
                AppCard {
                    Text("Student notes will appear here when you add them.")
                        .font(.subheadline)
                        .foregroundStyle(AppColors.secondaryText)
                }
            } else {
                ForEach(viewModel.recentNotes) { note in
                    NavigationLink {
                        StudentNoteDetailView(note: note)
                    } label: {
                        RecentNoteCard(note: note)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var loadingState: some View {
        VStack(spacing: 12) {
            ProgressView()
                .tint(AppColors.accentLight)
            Text("Loading classroom data...")
                .font(.subheadline)
                .foregroundStyle(AppColors.secondaryText)
        }
        .frame(maxWidth: .infinity, minHeight: 260)
    }

    private func errorState(message: String) -> some View {
        VStack(spacing: 14) {
            EmptyStateView(
                symbol: "exclamationmark.triangle",
                title: "Dashboard unavailable",
                message: message
            )
            Button("Try again") {
                Task {
                    await viewModel.refresh(in: modelContext)
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(AppColors.accent)
        }
        .frame(maxWidth: .infinity, minHeight: 260)
    }

    private func refreshError(message: String) -> some View {
        AppCard {
            VStack(alignment: .leading, spacing: 8) {
                Label("Couldn't refresh dashboard", systemImage: "exclamationmark.triangle.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColors.warning)
                Text(message)
                    .font(.caption)
                    .foregroundStyle(AppColors.secondaryText)
                Button("Retry") {
                    Task {
                        await viewModel.refresh(in: modelContext)
                    }
                }
                .font(.subheadline.weight(.semibold))
                .tint(AppColors.accentLight)
            }
        }
    }
}

private struct QuickAction<Destination: View>: View {
    let title: String
    let symbol: String
    let destination: Destination

    init(
        title: String,
        symbol: String,
        @ViewBuilder destination: () -> Destination
    ) {
        self.title = title
        self.symbol = symbol
        self.destination = destination()
    }

    var body: some View {
        NavigationLink {
            destination
        } label: {
            Label(title, systemImage: symbol)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 54)
                .foregroundStyle(AppColors.accentLight)
                .background(AppColors.card, in: RoundedRectangle(cornerRadius: 14))
        }
    }
}
