# Feature reference

## Authentication and session

The root view displays login until the in-memory authentication model becomes authenticated. The prototype login trims the username and compares it case-insensitively with `educator`; the password is `classroom123` and is case-sensitive. Empty username/password and invalid credentials produce errors.

Biometric login is optional. It is shown only when the preference is enabled and LocalAuthentication reports biometric availability. Settings persists the educator display name and biometric preference in `UserDefaults`. Logout resets session state and returns to login; it leaves student, attendance, and note records intact.

**Security boundary:** credentials are hardcoded prototype values. There is no remote account, credential vault, role-based authorization, or production security model.

## Dashboard

The Dashboard tab shows current-day student count and Present, Absent, Late, Not marked, and attendance-rate summaries. It offers quick navigation to common actions and displays recent saved student notes. Pull-to-refresh and a retry path are provided.

## Student management

- Add and edit student name, roll ID, subject group, enrollment date, and optional academic notes.
- Reject blank required fields and duplicate roll IDs (case-insensitive comparison).
- Search by name or roll ID, sort by name or roll ID, and filter by subject group and selected-date attendance status.
- Open a student profile with attendance summary, academic notes, recent attendance, category-grouped student notes, and actions to edit, add notes, view history, or delete.
- Student deletion is confirmed and cascades to related attendance and notes.

## Attendance

Choose an allowed date (today or earlier), then choose Present, Absent, or Late per student. Selecting a new status for the same student/day updates that record. Date selection and service validation both prevent future attendance. The student profile and history views show recorded history and calculated rate.

`AttendanceRecord.remarks` and a service update method exist, but no current screen edits remarks.

## Participation notes

Add notes from the global notes screen or a student's profile. The profile entry point preselects that student. Title, description, student, category, and created date are editable in the form. The list supports newest-first display, title/student-name search, category filtering, and detail navigation. Details provide edit and confirmed delete actions.

The model stores category raw values as strings. Unknown persisted raw values display using the app's category fallback behavior.

## Reports

Available ranges: Today, Last 7 days, Last 30 days, This month, and custom. Custom ranges are normalized to calendar days and rejected when start is after end.

Report content includes:

- Enrollment total for all currently saved students.
- Attendance entry count and Present/Absent/Late distribution for the selected range.
- Attendance rate: present records divided by recorded attendance entries; unmarked days are excluded.
- Daily stacked status counts and daily attendance-rate trend based on actual saved records.
- Student performance totals and rates, sorted by rate with deterministic tie-breaks.
- PDF containing application title, range, generated date, summary, and student performance table.

PDF file creation uses the app caches directory; `ShareLink` exposes the generated file to the system share interface. PDF rendering and sharing have not been exercised on an iOS device in this workspace.

## Settings and profile

Settings displays the local educator display name, fixed prototype username, role label, biometric availability and opt-in preference, app/version/deployment information, privacy text, and confirmed logout. Profile editing changes the local educator display name. No password is stored in the profile.

## Design and accessibility

The UI uses shared dark navy and blue design tokens, reusable cards and button components, SF Symbols, accessibility labels on key controls, and Reduce Motion-aware transitions/feedback in selected views. Visual testing, Dynamic Type review, and VoiceOver testing remain unverified on an Apple device or simulator.
