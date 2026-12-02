import SwiftUI

struct NoteFormView: View {
    let student: Student

    var body: some View {
        AddStudentNoteView(student: student)
    }
}
