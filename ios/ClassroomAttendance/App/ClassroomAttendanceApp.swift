import SwiftData
import SwiftUI

@main
struct ClassroomAttendanceApp: App {
    @State private var authentication = AuthenticationViewModel()
    private let modelContainer: ModelContainer?
    private let startupError: String?

    init() {
        do {
            modelContainer = try ModelContainerFactory.make()
            startupError = nil
        } catch {
            modelContainer = nil
            startupError = error.localizedDescription
        }
    }

    var body: some Scene {
        WindowGroup {
            if let modelContainer {
                RootView()
                    .environment(authentication)
                    .modelContainer(modelContainer)
            } else {
                PersistenceUnavailableView(message: startupError ?? "The local database could not be opened.")
            }
        }
    }
}

private struct RootView: View {
    @Environment(AuthenticationViewModel.self) private var authentication
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if authentication.isAuthenticated {
                MainTabView()
                    .transition(reduceMotion ? .identity : .opacity)
            } else {
                LoginView()
                    .transition(reduceMotion ? .identity : .opacity)
            }
        }
        .preferredColorScheme(.dark)
        .animation(
            reduceMotion ? nil : .easeInOut(duration: 0.2),
            value: authentication.isAuthenticated
        )
        .alert("Welcome back", isPresented: Binding(
            get: { authentication.successMessage != nil },
            set: { if !$0 { authentication.clearSuccessMessage() } }
        )) {
            Button("Continue") { authentication.clearSuccessMessage() }
        } message: {
            Text(authentication.successMessage ?? "You are signed in.")
        }
    }
}

private struct PersistenceUnavailableView: View {
    let message: String

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "externaldrive")
                .font(.largeTitle)
                .foregroundStyle(AppColors.error)
            Text("Classroom data unavailable")
                .font(.title2.bold())
            Text(message)
                .font(.body)
                .foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.background.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
}
