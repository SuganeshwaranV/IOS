import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                DashboardView()
            }
            .tabItem { Label("Today", systemImage: "square.grid.2x2.fill") }

            NavigationStack {
                StudentListView()
            }
            .tabItem { Label("Students", systemImage: "person.2.fill") }

            NavigationStack {
                AttendanceView()
            }
            .tabItem { Label("Attendance", systemImage: "checkmark.circle.fill") }

            NavigationStack {
                ReportsView()
            }
            .tabItem { Label("Reports", systemImage: "chart.bar.fill") }

            NavigationStack {
                CertificateListView()
            }
            .tabItem { Label("Certificates", systemImage: "checkmark.seal.fill") }

            NavigationStack {
                SettingsView()
            }
            .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
        .tint(AppColors.accentLight)
    }
}
