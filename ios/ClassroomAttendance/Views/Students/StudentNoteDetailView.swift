import SwiftData
import SwiftUI

struct StudentNoteDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let note: StudentNote

    @State private var viewModel = StudentNoteViewModel()
    @State private var showingDeleteConfirmation = false
    @State private var showingDeleteError = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                AppCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(note.title)
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        NoteCategoryBadge(category: note.category)

                        if let student = note.student {
                            NavigationLink {
                                StudentDetailView(student: student)
                            } label: {
                                Label(
                                    "\(student.fullName) · Roll \(student.rollID)",
                                    systemImage: "person.crop.circle"
                                )
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(AppColors.accentLight)
                            }
                        } else {
                            Label("Student unavailable", systemImage: "person.crop.circle")
                                .font(.subheadline)
                                .foregroundStyle(AppColors.secondaryText)
                        }

                        Divider().overlay(AppColors.border)

                        Text(note.description)
                            .font(.body)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Label(
                            note.createdAt.formatted(date: .complete, time: .shortened),
                            systemImage: "calendar"
                        )
                        .font(.caption)
                        .foregroundStyle(AppColors.secondaryText)
                    }
                }
            }
            .padding(18)
        }
        .navigationTitle("Note details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                NavigationLink {
                    AddStudentNoteView(note: note)
                } label: {
                    Image(systemName: "pencil")
                }
                .accessibilityLabel("Edit note")

                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    Image(systemName: "trash")
                }
                .accessibilityLabel("Delete note")
            }
        }
        .confirmationDialog(
            "Delete this note?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete note", role: .destructive) {
                if viewModel.delete(note, in: modelContext) {
                    dismiss()
                } else {
                    showingDeleteError = true
                }
            }
        } message: {
            Text("This permanently removes “\(note.title)” from the student's participation log.")
        }
        .alert("Couldn't delete note", isPresented: $showingDeleteError) {
            Button("OK", role: .cancel) {
                viewModel.clearErrorMessage()
            }
        } message: {
            Text(viewModel.errorMessage ?? "The note could not be deleted.")
        }
        .appScreenBackground()
    }
}
