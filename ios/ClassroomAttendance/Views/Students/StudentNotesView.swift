import SwiftData
import SwiftUI

struct StudentNotesView: View {
    @Query(sort: \StudentNote.createdAt, order: .reverse) private var notes: [StudentNote]
    @State private var viewModel: StudentNoteViewModel

    private let student: Student?

    private var notesInScope: [StudentNote] {
        guard let student else { return notes }
        return notes.filter { $0.student?.id == student.id }
    }

    private var filteredNotes: [StudentNote] {
        viewModel.filteredNotes(notes, for: student?.id)
    }

    init(student: Student? = nil) {
        self.student = student
        _viewModel = State(initialValue: StudentNoteViewModel(student: student))
    }

    var body: some View {
        @Bindable var filters = viewModel

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("\(filteredNotes.count) note\(filteredNotes.count == 1 ? "" : "s")")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppColors.secondaryText)
                    Spacer()
                    Menu {
                        Button("All categories") {
                            viewModel.selectedCategory = nil
                        }
                        ForEach(StudentNoteCategory.allCases) { category in
                            Button(category.rawValue) {
                                viewModel.selectedCategory = category
                            }
                        }
                    } label: {
                        Label(
                            viewModel.selectedCategory?.rawValue ?? "All categories",
                            systemImage: "line.3.horizontal.decrease"
                        )
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppColors.accentLight)
                    }
                    .accessibilityLabel("Filter notes by category")
                }

                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(AppColors.secondaryText)
                    TextField("Search students or note titles", text: $filters.searchText)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .accessibilityLabel("Search notes by student or title")
                    if !viewModel.searchText.isEmpty {
                        Button {
                            viewModel.searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(AppColors.secondaryText)
                        }
                        .accessibilityLabel("Clear note search")
                    }
                }
                .padding(13)
                .background(AppColors.card, in: RoundedRectangle(cornerRadius: 13))

                if filteredNotes.isEmpty {
                    EmptyStateView(
                        symbol: notesInScope.isEmpty ? "note.text" : "magnifyingglass",
                        title: notesInScope.isEmpty ? "No student notes" : "No matching notes",
                        message: notesInScope.isEmpty
                            ? "Add an observation or progress note to start the participation log."
                            : "Try another title, student name, or category."
                    )
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredNotes) { note in
                            NavigationLink {
                                StudentNoteDetailView(note: note)
                            } label: {
                                StudentNoteCard(note: note)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(18)
        }
        .navigationTitle("Student notes")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    AddStudentNoteView(student: student)
                } label: {
                    Label("Add note", systemImage: "plus")
                        .font(.subheadline.weight(.semibold))
                }
                .accessibilityLabel("Add student note")
            }
        }
        .appScreenBackground()
    }
}
