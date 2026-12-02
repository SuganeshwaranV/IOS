import SwiftData
import SwiftUI

struct StudentFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    private let existingStudent: Student?
    @State private var fullName: String
    @State private var rollID: String
    @State private var subjectGroup: String
    @State private var enrollmentDate: Date
    @State private var academicNotes: String
    @State private var fullNameError: String?
    @State private var rollIDError: String?
    @State private var subjectGroupError: String?
    @State private var errorMessage: String?
    @State private var showingSaveConfirmation = false

    init(student: Student? = nil) {
        existingStudent = student
        _fullName = State(initialValue: student?.fullName ?? "")
        _rollID = State(initialValue: student?.rollID ?? "")
        _subjectGroup = State(initialValue: student?.subjectGroup ?? "")
        _enrollmentDate = State(initialValue: student?.enrollmentDate ?? .now)
        _academicNotes = State(initialValue: student?.academicNotes ?? "")
    }

    var body: some View {
        Form {
            Section("Student information") {
                TextField("Full name", text: $fullName)
                    .textContentType(.name)
                    .textInputAutocapitalization(.words)
                    .accessibilityLabel("Student full name")
                    .onChange(of: fullName) { _, _ in fullNameError = nil }
                fieldError(fullNameError)

                TextField("Roll ID", text: $rollID)
                    .textInputAutocapitalization(.characters)
                    .accessibilityLabel("Student roll ID")
                    .onChange(of: rollID) { _, _ in rollIDError = nil }
                fieldError(rollIDError)

                TextField("Class / subject group", text: $subjectGroup)
                    .textInputAutocapitalization(.words)
                    .accessibilityLabel("Class or subject group")
                    .onChange(of: subjectGroup) { _, _ in subjectGroupError = nil }
                fieldError(subjectGroupError)

                DatePicker("Enrollment date", selection: $enrollmentDate, displayedComponents: .date)
            }

            Section("Academic notes") {
                TextField("Optional notes about learning goals or support", text: $academicNotes, axis: .vertical)
                    .lineLimit(3...7)
            }

            if let errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(AppColors.error)
                        .font(.footnote)
                }
            }

            Section {
                PrimaryButton(
                    title: existingStudent == nil ? "Save student" : "Save changes",
                    symbol: "checkmark"
                ) {
                    saveStudent()
                }
                .listRowBackground(Color.clear)
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppColors.background)
        .navigationTitle(existingStudent == nil ? "Add student" : "Edit student")
        .navigationBarTitleDisplayMode(.inline)
        .alert(existingStudent == nil ? "Student added" : "Student updated",
               isPresented: $showingSaveConfirmation) {
            Button("Done") { dismiss() }
        } message: {
            Text(existingStudent == nil
                 ? "The student is now in your roster."
                 : "Student details have been updated.")
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Cancel") { dismiss() }
            }
        }
    }

    @ViewBuilder
    private func fieldError(_ message: String?) -> some View {
        if let message {
            Text(message)
                .font(.footnote)
                .foregroundStyle(AppColors.error)
        }
    }

    private func saveStudent() {
        let validation = StudentViewModel.validateForm(
            fullName: fullName,
            rollID: rollID,
            subjectGroup: subjectGroup
        )
        fullNameError = validation.errors[.fullName]
        rollIDError = validation.errors[.rollID]
        subjectGroupError = validation.errors[.subjectGroup]
        errorMessage = nil
        guard validation.isValid else { return }

        do {
            try DataService.saveStudent(
                existingStudent,
                fullName: fullName,
                rollID: rollID,
                subjectGroup: subjectGroup,
                enrollmentDate: enrollmentDate,
                academicNotes: academicNotes,
                in: modelContext
            )
            showingSaveConfirmation = true
        } catch {
            if let field = StudentViewModel.field(for: error) {
                switch field {
                case .fullName:
                    fullNameError = error.localizedDescription
                case .rollID:
                    rollIDError = error.localizedDescription
                case .subjectGroup:
                    subjectGroupError = error.localizedDescription
                }
            } else {
                errorMessage = error.localizedDescription
            }
        }
    }
}
