import SwiftUI

struct StudentFilterView: View {
    let subjectGroups: [String]
    @Binding var selectedSubjectGroup: String?
    @Binding var selectedStatus: StudentAttendanceFilter
    let hasActiveFilters: Bool
    let onClear: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Menu {
                    Button("All groups") {
                        selectedSubjectGroup = nil
                    }
                    ForEach(subjectGroups, id: \.self) { group in
                        Button(group) {
                            selectedSubjectGroup = group
                        }
                    }
                } label: {
                    filterLabel(selectedSubjectGroup ?? "All groups", symbol: "person.3")
                }

                Menu {
                    ForEach(StudentAttendanceFilter.allCases) { filter in
                        Button(filter.title) {
                            selectedStatus = filter
                        }
                    }
                } label: {
                    filterLabel(selectedStatus.title, symbol: "checkmark.circle")
                }
                Spacer(minLength: 0)
            }

            if hasActiveFilters {
                Button("Clear search and filters", action: onClear)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppColors.accentLight)
            }
        }
    }

    private func filterLabel(_ title: String, symbol: String) -> some View {
        Label(title, systemImage: symbol)
            .font(.caption.weight(.medium))
            .lineLimit(1)
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .foregroundStyle(AppColors.accentLight)
            .background(AppColors.card, in: Capsule())
    }
}
