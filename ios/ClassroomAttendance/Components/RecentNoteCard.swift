import SwiftUI

struct RecentNoteCard: View {
    let note: StudentNote

    var body: some View {
        StudentNoteCard(note: note)
    }
}
