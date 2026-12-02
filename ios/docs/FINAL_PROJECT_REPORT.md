# Final project report

**Report date:** 2026-11-27

## Project overview

Classroom Student Attendance & Participation Log is a SwiftUI iOS app for educator login, student records, daily attendance, student-linked notes, and attendance reporting. It targets iOS 17 and uses a persistent local SwiftData container.

## Implemented features

- In-memory prototype login gate with manual login, optional LocalAuthentication sign-in, and logout.
- Student roster CRUD, search, sorting, subject-group and attendance-status filters, profile details, and related-record cascade deletion.
- Attendance marking/update for current or previous dates, per-student history, same-day duplicate prevention, and dashboard summaries.
- Student notes with five categories, validation, student association, search/filtering, detail, edit, and confirmed deletion.
- Date-filtered report summary, Swift Charts visualizations, student performance, native PDF generation, and share interface integration.
- Local educator display-name and biometric preferences, application information, privacy text, and logout.
- Shared dark-theme design tokens, reusable UI components, and an existing configured 1024×1024 app-icon asset.
- README, architecture/database/feature/testing/user documentation, and root Git ignore rules.

## Architecture

The app uses an MVVM-style layout with SwiftData models, SwiftUI views, observable view models, and focused services. The root app creates and injects a persistent model container and authentication view model. Some view forms/detail flows call `DataService` directly, so the implementation is not strict MVVM at every persistence call site.

## Technology stack

- Swift 5 and SwiftUI.
- iOS 17 deployment target; Xcode 16 project metadata.
- SwiftData, LocalAuthentication, Swift Charts, UIKit PDF renderer, `UserDefaults`, and XCTest.
- No external package manager or third-party dependency is declared.

## Database design

`Student` has unique `id` and `rollID` properties and cascade relationships to `[AttendanceRecord]` and `[StudentNote]`. Child `student` relationships are optional inverses. `AttendanceRecord` contains date, `AttendanceStatus`, and optional remarks; its date is normalized to the start of the calendar day. `StudentNote` contains title, description, category raw value as `String`, creation date, and student relationship. The database is local; no cloud sync or explicit schema migration policy is configured.

See [Database design](DATABASE_DESIGN.md) for full property details and a Mermaid relationship diagram.

## Testing results

There are 29 XCTest methods across `ClassroomAttendanceTests/AppLogicTests.swift` and `ClassroomAttendanceTests/CertificateVerificationTests.swift`. Test source covers authentication, settings, CRUD, attendance calculations, note workflows, report calculations, dashboard refresh, PDF data generation, certificate hashing, duplicate detection, and conservative verification status behavior.

- **NOT TESTED:** XCTest suite. VS Code discovery had no registered test controller or discovered test cases.
- **BLOCKED:** Native Xcode build, simulator/device run, signing, and biometric UI testing. This workspace is Windows-based and has no Swift or Xcode toolchain.
- **PASS:** Project-file inspection confirms an iOS 17 deployment target and a shared app/test scheme. This is not a successful build result.
- **NOT TESTED:** On-disk persistence across a real app restart; model unit tests use in-memory configurations.
- **NOT TESTED:** UI layout, VoiceOver/Dynamic Type, PDF share presentation, or actual screenshot capture.
- **NOT IMPLEMENTED:** Trusted issuer verification and cryptographic PDF signature validation.

No successful native build or passing test result is claimed. See [Testing report](TESTING_REPORT.md) for the full status table.

## Build status

**BLOCKED:** The app must be built and tested on macOS using a compatible Xcode installation. The project currently uses the placeholder bundle identifier `com.example.ClassroomAttendance`; physical-device signing requires a unique identifier and an appropriate development team.

## Known limitations

- Hardcoded prototype credentials and in-memory session state; no production identity or authorization.
- Local educator settings only; no persisted educator account model.
- On-device data only; no application-managed cloud synchronization or backup.
- No defined SwiftData schema migration plan.
- Attendance remarks can be represented and updated by a service but have no editor in the current UI.
- No real simulator/device screenshots or native validation results are available.
- App Store readiness has not been assessed.

## Future improvements

1. Implement a production identity and authorization architecture.
2. Add attendance remarks editing and test its persistence.
3. Define schema migration and recovery behavior.
4. Add UI/accessibility tests and validate on supported iOS simulators/devices.
5. Capture genuine screenshots and verify responsive layouts and VoiceOver.
6. Configure a production bundle ID, signing, privacy disclosures, and release metadata.

## Final structure

```text
.
├── .gitignore
├── README.md
├── ClassroomAttendance.xcodeproj/
│   └── xcshareddata/xcschemes/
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
└── docs/
    ├── ARCHITECTURE.md
    ├── DATABASE_DESIGN.md
    ├── FEATURES.md
    ├── FINAL_PROJECT_REPORT.md
    ├── PROJECT_OVERVIEW.md
    ├── TESTING_REPORT.md
    └── USER_GUIDE.md
```
