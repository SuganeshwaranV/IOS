# User guide

This guide describes the implemented prototype application. The demo credentials are not production credentials.

## 1. Open the application

On macOS with Xcode installed, open `ClassroomAttendance.xcodeproj`, choose the `ClassroomAttendance` scheme and an iOS 17+ simulator, then run. See the README for command-line build steps. A native build has not yet been verified in this project workspace.

## 2. Log in

Enter:

- Username: `educator`
- Password: `classroom123`

Tap **Sign In**. Invalid or empty credentials display an error. These credentials are hardcoded for demonstration only.

## 3. Use Face ID or Touch ID

Biometric sign-in requires a supported device with biometrics enrolled and the app preference enabled:

1. Sign in manually.
2. Open **Settings**.
3. Enable **Biometric login** if the device reports biometrics as available.
4. Log out.
5. On the login screen, tap **Continue with Face ID** or **Continue with Touch ID** and complete the system prompt.

Manual username/password sign-in remains available. Biometric sign-in has not been tested on device in this workspace.

## 4. View the dashboard

The **Today** tab presents the daily student and attendance counts, attendance percentage, quick actions, and recent notes. Pull down to refresh the dashboard. Use the quick-action cards or the tab bar to navigate.

## 5. Add a student

1. Open **Students** and tap **Add student**, or use the dashboard's **Add student** quick action.
2. Enter full name, roll ID, and class/subject group.
3. Choose an enrollment date and optionally enter academic notes.
4. Tap **Save student**.

Required values are validated. Roll IDs are checked for duplicates without case sensitivity.

## 6. Search for a student

On **Students**, enter a name or roll ID in the search bar. Optionally select a subject group, choose an attendance status for the selected date, and toggle sorting between name and roll ID. Change the date picker to filter by a different attendance day.

## 7. Edit student information

Open a student row to view the profile. Tap **Edit student**, update the fields, and choose **Save changes**. The student's `updatedAt` value is refreshed when saved.

## 8. View student details

Open a row in **Students**. The profile shows identity and enrollment details, attendance overview, recent records, academic notes, and recent notes grouped by category. From here you can add a note, open the full note list, view attendance history, edit the student, or request confirmed deletion.

Deleting a student also deletes the related attendance and note records through cascade relationships.

## 9. Mark daily attendance

1. Open **Attendance**.
2. Choose today or a previous date; future dates are not allowed.
3. Tap **Present**, **Absent**, or **Late** on a student's row.
4. Confirm the save feedback.

Selecting another status for the same student on that day updates the existing record. The dashboard and reports calculate attendance rate from recorded entries only; not-marked days are excluded.

## 10. View attendance history

Open a student's profile and tap **View all** next to Attendance history. Select a cutoff date to show records through that day. The screen shows Present, Absent, Late, and rate metrics. Attendance remarks can be stored by the model/service but cannot currently be edited from the UI.

## 11. Add and manage participation notes

Open **Student notes** from a dashboard quick action or a student's profile:

1. Tap **Add note**.
2. Enter a title and description.
3. Select the associated student (a student profile entry point preselects it).
4. Choose a category and created date.
5. Tap **Save note**.

Use the search field to search title or student name. Use the category menu to filter. Tap a note to view details. Use the pencil action to edit or the trash action to delete after confirmation.

## 12. View reports

Open **Reports**. Choose Today, Last 7 days, Last 30 days, This month, or Custom. For Custom, choose a start and end date; the start cannot be after the end. Review the attendance cards, daily chart, status distribution, attendance trend, and student performance list.

## 13. Export a PDF report

On a valid report range, tap **Export PDF report**. When generation succeeds, tap **Preview and share PDF** to open the system share interface. The generated document includes the selected date range, generated date, summary, and student performance table. This workflow has not been tested on an iOS simulator/device in this workspace.

## 14. Use Settings

Open **Settings**:

- Tap the educator profile row to change the locally stored display name.
- Check biometric availability and set the biometric login preference.
- Review application version, minimum iOS information, and privacy information.
- Use the **Account** section to log out.

The username remains the fixed prototype username. Passwords are not stored in the local profile.

## 15. Log out

Tap **Log out** and confirm. The app returns to the login screen. Student, attendance, and note data remain in the local database. Sign in again with the prototype credentials to continue.
