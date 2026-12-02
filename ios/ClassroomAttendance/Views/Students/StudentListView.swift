import SwiftData
import SwiftUI

struct StudentListView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Query(sort: \Student.fullName) private var students: [Student]
    @State private var viewModel = StudentViewModel()
    @State private var selectedDate = Date.now

    private var filteredStudents: [Student] {
        viewModel.filteredStudents(students, on: selectedDate)
    }

    var body: some View {
        @Bindable var filters = viewModel

        VStack(spacing: 12) {
            HStack {
                Text("\(students.count) enrolled")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppColors.secondaryText)
                Spacer()
                Button {
                    viewModel.toggleSortOrder()
                } label: {
                    Label(
                        viewModel.sortOrder == .name ? "Name" : "Roll ID",
                        systemImage: viewModel.sortOrder == .name ? "textformat.abc" : "number"
                    )
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppColors.accentLight)
                }
                .accessibilityLabel("Sort students by \(viewModel.sortOrder == .name ? "name" : "roll ID")")
            }

            DatePicker("Attendance date", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.compact)
                .tint(AppColors.accentLight)

            StudentSearchBar(text: $filters.searchText)

            StudentFilterView(
                subjectGroups: StudentViewModel.subjectGroups(in: students),
                selectedSubjectGroup: $filters.selectedSubjectGroup,
                selectedStatus: $filters.selectedStatus,
                hasActiveFilters: viewModel.hasActiveFilters,
                onClear: { viewModel.clearFilters() }
            )

            if filteredStudents.isEmpty {
                Spacer()
                EmptyStateView(
                    symbol: students.isEmpty ? "person.2" : "magnifyingglass",
                    title: students.isEmpty ? "No students yet" : "No matching students",
                    message: students.isEmpty
                        ? "Add a student to start building your classroom roster."
                        : "Try changing your search or filters."
                )
                Spacer()
            } else {
                List {
                    ForEach(filteredStudents) { student in
                        StudentRowView(student: student, date: selectedDate)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 5, leading: 0, bottom: 5, trailing: 0))
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .navigationTitle("Students")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    AddStudentView()
                } label: {
                    Label("Add student", systemImage: "plus")
                        .font(.subheadline.weight(.semibold))
                }
                .accessibilityLabel("Add student")
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.18), value: viewModel.searchText)
        .appScreenBackground()
    }
}
