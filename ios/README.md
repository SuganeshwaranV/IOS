# Classroom Student Attendance & Participation Log

A native iOS application for educators to maintain a student roster, record daily attendance, keep student participation and progress notes, and review attendance reports. The app uses SwiftUI and SwiftData for a local, on-device workflow.

> **Project status:** The Xcode project targets iOS 17 and contains an XCTest target. This workspace is Windows-based. A native Xcode build, simulator run, and XCTest execution have not been completed here. See [the testing report](docs/TESTING_REPORT.md) for verified status.

## Overview

### Problem statement

Classroom attendance, student details, and day-to-day observations can be difficult to keep together when recorded across separate paper or digital records. Educators need a simple way to view the roster, update attendance, and retain relevant student notes over time.

### Objectives

- Maintain student records and prevent duplicate roll IDs through application validation.
- Record one attendance status per student per calendar day while retaining historical records.
- Keep academic, participation, behaviour, improvement, and general-observation notes associated with a student.
- Present attendance summaries and trends based on saved records.
- Keep classroom records local to the device and provide a dark, accessible SwiftUI interface.

## Key features

- Prototype educator login, optional opt-in Face ID / Touch ID, and logout.
- Dashboard with enrolled, present, absent, late, and not-marked counts.
- Student create, view, edit, and delete flows; search, sort, subject-group and attendance-status filtering.
- Attendance marking and updates for today or previous dates; future dates are disallowed.
- Per-student attendance history and attendance-rate summary.
- Student notes with five categories, validation, search, category filtering, editing, and confirmed deletion.
- Recent notes on the dashboard and category-grouped notes on student profiles.
- Reports with Today, Last 7 days, Last 30 days, This month, and custom date ranges.
- Daily attendance, distribution, and attendance-trend charts; student performance list.
- Native PDF generation and system sharing through `ShareLink`.
- Certificate upload and authenticity review workflow with PDFKit, Vision, CryptoKit, duplicate detection, QR inspection, audit history, and conservative verification statuses.
- Local educator display-name and biometric-preference settings.
- Central dark-theme tokens, reusable components, and a configured app icon.

## Technology stack

| Area | Implementation |
|---|---|
| Language / UI | Swift 5, SwiftUI |
| Minimum deployment target | iOS 17.0 |
| Project metadata | Xcode 16 project format |
| Persistence | SwiftData, persistent `ModelContainer` |
| Authentication | Local prototype credential check; Apple LocalAuthentication for optional biometrics |
| Charts | Swift Charts |
| PDF export | UIKit `UIGraphicsPDFRenderer`, SwiftUI `ShareLink` |
| Local preferences | `UserDefaults` |
| Tests | XCTest target, two test source files |
| Third-party packages | None declared in the project |

## Architecture

The app follows an **MVVM-style** organization:

- **Models** define SwiftData entities and attendance/note categories.
- **Views** render SwiftUI screens, read persisted data with `@Query`, and present navigation and user feedback.
- **ViewModels** hold observable form/filter state and reusable validation and calculation logic.
- **Services** implement authentication, SwiftData CRUD operations, attendance updates, biometrics, and PDF generation.
- **Persistence** creates the shared on-device `ModelContainer`.

This is MVVM-style, rather than a strict separation at every call site: some form/detail views obtain `ModelContext` from the environment and call `DataService` directly. See [Architecture](docs/ARCHITECTURE.md).

## Project structure

```text
.
├── ClassroomAttendance.xcodeproj/
│   ├── project.pbxproj
│   └── xcshareddata/xcschemes/ClassroomAttendance.xcscheme
├── ClassroomAttendance/
│   ├── App/
│   ├── Assets.xcassets/
│   ├── Components/
│   ├── Models/
│   ├── Persistence/
│   ├── Services/
│   ├── ViewModels/
│   └── Views/
│       ├── Attendance/
│       ├── Authentication/
│       ├── Dashboard/
│       ├── Reports/
│       ├── Settings/
│       └── Students/
├── ClassroomAttendanceTests/
│   └── AppLogicTests.swift
├── docs/
├── .gitignore
└── README.md
```

An empty nested `ClassroomAttendance/ClassroomAttendance/` directory was present during inspection; it contains no source files and was retained. The Xcode project uses synchronized source groups.

## Data models

| Model | Purpose |
|---|---|
| `Student` | Student identity and profile fields; owns attendance records and notes. |
| `AttendanceRecord` | Historical status and optional remarks for a student on a calendar date. |
| `StudentNote` | Student-linked note with title, description, category, and creation date. |

`Student` has cascade-delete relationships to both `AttendanceRecord` and `StudentNote`. The inverse `student` properties on those records are optional in the SwiftData model. Full property and relationship details are in [Database design](docs/DATABASE_DESIGN.md).

## Authentication flow

The app begins at a root authentication gate. The signed-out view accepts the prototype credentials below; successful authentication exposes the tab interface. Authentication state is held in memory and logout returns to the login screen without deleting SwiftData records.

```text
Username: educator
Password: classroom123
```

These are demo credentials defined in the source, not a production account. Biometric sign-in is offered only after it is enabled in Settings and the device reports biometric availability. Manual login remains available. Biometrics unlock the local prototype session; there is no remote identity service or credential vault.

## Attendance workflow and calculation

Choose the Attendance tab, select today or a previous date, then select Present, Absent, or Late for each student. Marking a student again on the same calendar day updates the existing record. The service rejects future dates.

Attendance rate is **present records ÷ recorded attendance entries × 100**, rounded to an integer. Unmarked days are excluded from the denominator. The report pipeline deduplicates entries by student and calendar day and limits report records to currently enrolled students. `AttendanceRecord` supports optional remarks, but the current attendance screen does not expose a remarks editor.

## Student participation workflow

Add a note from a student profile or the notes screen. Choose a student, category, creation date, and provide a non-empty title and description. Categories are Academic Progress, Classroom Participation, Behaviour, Improvement, and General Observation. Notes can be searched by student name or title, filtered by category, opened, edited, and deleted after confirmation.

## Reports and analytics

Select one of the date presets or a custom start and end date. The app shows summary cards, daily Present/Absent/Late counts, status distribution, attendance-percentage trend, and per-student performance. Invalid custom ranges are rejected. Export generates a PDF containing the selected range, generation date, summary, and student performance table, then offers the system share interface.

## Screenshots

No genuine simulator or device screenshots were present in the workspace at inspection time. No mockups are presented as screenshots. Add actual captures under `docs/screenshots/` and link them here after capturing the running application.

## Setup, build, and run

### Requirements

- A Mac running a macOS version supported by the installed Xcode.
- Xcode 16 or newer is recommended; the project metadata records Xcode 16 and the iOS 17 deployment target.
- An iOS 17 or newer simulator, or a supported physical iPhone/iPad.
- A development team and suitable signing configuration for physical-device installation.

The project does not independently declare a minimum macOS version. Check Apple's Xcode system requirements for the Xcode release installed on the Mac.

### Open and run in Xcode

1. On macOS, install and open Xcode.
2. Open `ClassroomAttendance.xcodeproj`.
3. Select the `ClassroomAttendance` scheme.
4. Choose an iOS 17+ simulator and press **Run**.
5. Sign in with the prototype credentials above.

The bundle identifier currently uses `com.example.ClassroomAttendance`. Before installing on a physical device or distributing the app, set a unique bundle identifier and select a development team under **Signing & Capabilities**. Automatic signing is configured in the project.

### Command-line build and tests

Run these commands from the project root on a Mac with Xcode command-line tools installed. The commands are instructions, not evidence that a build or test run succeeded.

```sh
xcodebuild -project ClassroomAttendance.xcodeproj \
  -scheme ClassroomAttendance \
  -destination 'generic/platform=iOS Simulator' \
  build
```

```sh
xcodebuild -project ClassroomAttendance.xcodeproj \
  -scheme ClassroomAttendance \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  test
```

Replace `iPhone 16` with a simulator installed in the selected Xcode version.

### Face ID / Touch ID demonstration

1. Use a simulator/device with biometrics available and enrolled.
2. Sign in with the prototype credentials.
3. Open **Settings** and enable **Biometric login**.
4. Log out, then use **Continue with Face ID** or **Continue with Touch ID** on the login screen.
5. To test simulator Face ID, use **Features > Face ID > Enrolled**, then choose matching or non-matching face.

Biometric interaction has not been tested in this workspace.

### Development on Windows

The source and documentation can be edited in VS Code on Windows. The current environment does not provide Swift, `swiftc`, Xcode, or `xcodebuild`; native compilation, simulator execution, code signing, and XCTest must be completed on macOS with Xcode.

## Testing

The project contains 29 XCTest methods across `ClassroomAttendanceTests/AppLogicTests.swift` and `ClassroomAttendanceTests/CertificateVerificationTests.swift`, covering authentication, settings, student validation/CRUD, attendance calculations and updates, notes, reports, dashboard refresh, PDF data generation, certificate hashing, duplicate IDs, and unverified status behavior. Tests use an in-memory SwiftData configuration for data tests.

**Actual status:** The tests have not been executed. VS Code test discovery reported no registered test controller and no discovered test items; native XCTest requires the unavailable Xcode toolchain. See the [testing report](docs/TESTING_REPORT.md) for per-area status and evidence.

## Known limitations

- Authentication uses hardcoded prototype credentials and in-memory session state; it is not production authentication or a production access-control boundary.
- Educator name and biometric preference are local `UserDefaults` values; there is no educator account model or remote profile.
- SwiftData data is local to the app. No cloud synchronization or application-managed backup is implemented.
- No migration plan for future SwiftData schema changes is defined.
- Attendance remarks have a model and service update method but no current editing UI.
- Automated tests, native build, simulator/device behavior, accessibility on-device, and visual layout have not been verified in this Windows workspace.
- The project uses the placeholder bundle identifier `com.example.ClassroomAttendance`.
- App Store readiness has not been assessed.

## Future enhancements

- Replace demo login with a secure production identity and authorization design.
- Add user-visible attendance remarks editing and tests for it.
- Add automated UI/accessibility tests and run the complete XCTest suite on Xcode.
- Define and verify SwiftData schema migration and recovery behavior.
- Consider secure, consent-based backup or synchronization.
- Capture genuine simulator/device screenshots and perform layout/accessibility review.
- Configure the production bundle identifier, signing, privacy disclosures, and release metadata.

## Developer information

Fill these placeholders with verified information before submitting the project:

- **Developer:** `[Your name]`
- **Course / institution:** `[Course or institution, if applicable]`
- **Contact:** `[Email or portfolio URL]`

## Documentation

- [Project overview](docs/PROJECT_OVERVIEW.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Database design](docs/DATABASE_DESIGN.md)
- [Features](docs/FEATURES.md)
- [Testing report](docs/TESTING_REPORT.md)
- [User guide](docs/USER_GUIDE.md)
- [Final project report](docs/FINAL_PROJECT_REPORT.md)
- [Windows development guide](WINDOWS_DEVELOPMENT_GUIDE.md)
- [Mac/Xcode build guide](MAC_XCODE_BUILD_GUIDE.md)
- [Project readiness report](PROJECT_READINESS_REPORT.md)
- [Known issues](KNOWN_ISSUES.md)
