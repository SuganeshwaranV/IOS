import SwiftUI

struct EditStudentView: View {
    let student: Student

    var body: some View {
        StudentFormView(student: student)
    }
}
