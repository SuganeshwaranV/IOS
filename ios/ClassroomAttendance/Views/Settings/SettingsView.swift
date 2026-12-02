import SwiftUI

struct SettingsView: View {
    @Environment(AuthenticationViewModel.self) private var authentication
    @State private var viewModel = SettingsViewModel()
    @State private var showingLogoutConfirmation = false
    @State private var showingPrivacyInformation = false

    var body: some View {
        List {
            Section("Educator profile") {
                NavigationLink {
                    EducatorProfileView(viewModel: viewModel)
                } label: {
                    SettingsRowView(
                        symbol: "person.crop.circle.fill",
                        title: viewModel.educatorName,
                        subtitle: "Educator · \(viewModel.username)",
                        value: "Edit"
                    )
                }
                .listRowBackground(AppColors.card)
            }

            Section("Security") {
                SettingsRowView(
                    symbol: viewModel.biometricAvailability.symbol,
                    title: viewModel.biometricAvailability.name,
                    subtitle: viewModel.biometricAvailability.isAvailable
                        ? "Biometric hardware is ready on this device."
                        : (viewModel.biometricAvailability.unavailableMessage ?? "Biometrics are unavailable."),
                    value: viewModel.biometricAvailability.isAvailable ? "Available" : "Unavailable"
                )
                .listRowBackground(AppColors.card)

                Toggle(
                    isOn: Binding(
                        get: { viewModel.biometricLoginEnabled },
                        set: { _ = viewModel.setBiometricLoginEnabled($0) }
                    )
                ) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Biometric login")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.white)
                        Text("When enabled and supported, biometrics are offered at sign-in.")
                            .font(.caption)
                            .foregroundStyle(AppColors.secondaryText)
                    }
                }
                .tint(AppColors.accent)
                .disabled(!viewModel.biometricAvailability.isAvailable)
                .accessibilityLabel("Enable biometric login")
                .listRowBackground(AppColors.card)

                SettingsRowView(
                    symbol: "key.horizontal",
                    title: "Manual login",
                    subtitle: "Username and password sign-in remains available. Passwords are not stored in profile information.",
                    value: "Available"
                )
                .listRowBackground(AppColors.card)
            }

            Section("Application") {
                SettingsRowView(
                    symbol: "checklist",
                    title: "Classroom Student Attendance & Participation Log",
                    subtitle: "Student roster, attendance, participation notes, and reports.",
                    value: nil
                )
                .listRowBackground(AppColors.card)

                LabeledContent("Application version", value: AppConfiguration.version)
                    .listRowBackground(AppColors.card)
                LabeledContent("Minimum iOS version", value: "iOS 17 or later")
                    .listRowBackground(AppColors.card)
            }

            Section("Privacy") {
                Button {
                    showingPrivacyInformation = true
                } label: {
                    SettingsRowView(
                        symbol: "hand.raised",
                        title: "Privacy information",
                        subtitle: "Learn how this prototype handles classroom data.",
                        value: nil
                    )
                }
                .buttonStyle(.plain)
                .listRowBackground(AppColors.card)
            }

            Section("Account") {
                Button(role: .destructive) {
                    showingLogoutConfirmation = true
                } label: {
                    SettingsRowView(
                        symbol: "rectangle.portrait.and.arrow.right",
                        title: "Log out",
                        subtitle: "Your local classroom records will remain on this device.",
                        value: nil,
                        tint: AppColors.error
                    )
                }
                .listRowBackground(AppColors.card)
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppColors.background)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "Log out of \(AppConfiguration.name)?",
            isPresented: $showingLogoutConfirmation,
            titleVisibility: .visible
        ) {
            Button("Log out", role: .destructive) {
                authentication.logout()
            }
        } message: {
            Text("You will need to sign in again. Student, attendance, and note data will not be deleted.")
        }
        .alert("Privacy information", isPresented: $showingPrivacyInformation) {
            Button("Done", role: .cancel) {}
        } message: {
            Text("Classroom records are stored locally using SwiftData. This prototype does not send student records to an application server. Do not enter sensitive information that should not be stored on this device.")
        }
        .appScreenBackground()
    }
}
