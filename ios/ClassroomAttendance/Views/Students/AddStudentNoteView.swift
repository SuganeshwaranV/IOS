import SwiftData
import SwiftUI

struct AddStudentNoteView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Student.fullName) private var students: [Student]
    @State private var viewModel: StudentNoteViewModel
    @State private var showingSaveConfirmation = false

    init(student: Student? = nil, note: StudentNote? = nil) {
        _viewModel = State(initialValue: StudentNoteViewModel(note: note, student: student))
    }

    var body: some View {
        @Bindable var form = viewModel

        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                AppCard {
                    VStack(alignment: .leading, spacing: 13) {
                        Text("Note information")
                            .font(.headline)
                            .foregroundStyle(.white)

                        TextField("Note title", text: $form.title)
                            .textInputAutocapitalization(.sentences)
                            .accessibilityLabel("Note title")
                            .onChange(of: form.title) { _, _ in
                                viewModel.clearError(for: .title)
                            }
                        fieldError(viewModel.validationErrors[.title])

                        Picker("Student", selection: $form.selectedStudentID) {
                            Text("Select a student").tag(UUID?.none)
                            ForEach(students) { student in
                                Text("\(student.fullName) · \(student.rollID)")
                                    .tag(Optional(student.id))
                            }
                        }
                        .tint(AppColors.accentLight)
                        .accessibilityLabel("Select student")
                        .onChange(of: form.selectedStudentID) { _, _ in
                            viewModel.clearError(for: .student)
                        }
                        fieldError(viewModel.validationErrors[.student])

                        Picker("Category", selection: $form.category) {
                            ForEach(StudentNoteCategory.allCases) { category in
                                Text(category.rawValue).tag(category)
                            }
                        }
                        .tint(AppColors.accentLight)

                        DatePicker(
                            "Created date",
                            selection: $form.createdAt,
                            displayedComponents: .date
                        )
                        .tint(AppColors.accentLight)
                    }
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Observation")
                            .font(.headline)
                            .foregroundStyle(.white)
                        TextField(
                            "Describe the observation or progress",
                            text: $form.noteDescription,
                            axis: .vertical
                        )
                        .lineLimit(5...12)
                        .textInputAutocapitalization(.sentences)
                        .accessibilityLabel("Note description")
                        .onChange(of: form.noteDescription) { _, _ in
                            viewModel.clearError(for: .description)
                        }
                        fieldError(viewModel.validationErrors[.description])
                    }
                }

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(AppColors.error)
                        .padding(.horizontal, 4)
                }

                PrimaryButton(
                    title: viewModel.isEditing ? "Save changes" : "Save note",
                    symbol: "checkmark",
                    isDisabled: viewModel.isSaving,
                    isLoading: viewModel.isSaving
                ) {
                    if viewModel.save(students: students, in: modelContext) {
                        showingSaveConfirmation = true
                    }
                }
            }
            .padding(18)
        }
        .navigationTitle(viewModel.isEditing ? "Edit note" : "Add student note")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Cancel") { dismiss() }
            }
        }
        .alert(
            viewModel.isEditing ? "Note updated" : "Note saved",
            isPresented: $showingSaveConfirmation
        ) {
            Button("Done") { dismiss() }
        } message: {
            Text(viewModel.successMessage ?? "The note has been saved.")
        }
        .appScreenBackground()
    }

    @ViewBuilder
    private func fieldError(_ message: String?) -> some View {
        if let message {
            Text(message)
                .font(.footnote)
                .foregroundStyle(AppColors.error)
        }
    }
}
