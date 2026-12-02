import SwiftUI

struct EducatorProfileView: View {
    let viewModel: SettingsViewModel

    @Environment(\.dismiss) private var dismiss
    @State private var educatorName: String
    @State private var showingSaveConfirmation = false

    init(viewModel: SettingsViewModel) {
        self.viewModel = viewModel
        _educatorName = State(initialValue: viewModel.educatorName)
    }

    var body: some View {
        @Bindable var profile = viewModel

        Form {
            Section("Profile") {
                TextField("Educator name", text: $educatorName)
                    .textContentType(.name)
                    .textInputAutocapitalization(.words)
                    .accessibilityLabel("Educator name")
                    .onChange(of: educatorName) { _, _ in
                        profile.clearProfileError()
                    }
                if let error = viewModel.profileErrorMessage {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(AppColors.error)
                }

                LabeledContent("Username", value: viewModel.username)
                LabeledContent("Role", value: viewModel.role)
            }

            Section {
                PrimaryButton(title: "Save profile", symbol: "checkmark") {
                    if profile.updateEducatorName(educatorName) {
                        educatorName = viewModel.educatorName
                        showingSaveConfirmation = true
                    }
                }
                .listRowBackground(Color.clear)
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppColors.background)
        .navigationTitle("Educator profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Cancel") { dismiss() }
            }
        }
        .alert("Profile saved", isPresented: $showingSaveConfirmation) {
            Button("Done") { dismiss() }
        } message: {
            Text("Your educator name has been saved on this device.")
        }
        .appScreenBackground()
    }
}
