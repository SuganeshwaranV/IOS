import SwiftUI

struct StudentNoteCard: View {
    let note: StudentNote
    var showsStudent = true

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 9) {
                HStack(alignment: .top, spacing: 10) {
                    Text(note.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    NoteCategoryBadge(category: note.category)
                }

                if showsStudent {
                    Label(note.student?.fullName ?? "Student unavailable", systemImage: "person")
                        .font(.caption)
                        .foregroundStyle(AppColors.accentLight)
                }

                Text(note.description)
                    .font(.subheadline)
                    .foregroundStyle(AppColors.secondaryText)
                    .lineLimit(3)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(note.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2)
                    .foregroundStyle(AppColors.secondaryText)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
