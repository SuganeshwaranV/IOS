# Architecture

## Overview

The codebase uses an MVVM-style organization with SwiftUI, SwiftData, and focused service types. Xcode file-system-synchronized groups include source files under `ClassroomAttendance/` and tests under `ClassroomAttendanceTests/`.

```mermaid
flowchart TD
    App[ClassroomAttendanceApp]
    Factory[ModelContainerFactory]
    Gate[RootView authentication gate]
    AuthVM[AuthenticationViewModel]
    Tabs[MainTabView]
    Views[SwiftUI feature views]
    VM[Observable ViewModels]
    Services[Services]
    Context[SwiftData ModelContext]
    Store[(Local SwiftData store)]

    App --> Factory
    App --> Gate
    Factory --> Context
    Gate --> AuthVM
    Gate --> Tabs
    Tabs --> Views
    Views --> VM
    Views --> Services
    VM --> Services
    Services --> Context
    Views --> Context
    Context --> Store
    Store --> Views
```

The diagram reflects the actual project: some forms and detail views call `DataService` directly through an environment-provided `ModelContext`; not every persistence action is routed through a ViewModel.

## Responsibilities

### Models

`Models/` contains the SwiftData `@Model` types (`Student`, `AttendanceRecord`, `StudentNote`, `Certificate`, and `CertificateAuditEntry`) plus the `AttendanceStatus`, `CertificateVerificationStatus`, and `StudentNoteCategory` enums.

### Views

`Views/` contains the login, dashboard, tab navigation, student, attendance, note, report, and settings interfaces. `@Query` reads persisted entities in list-oriented screens. Forms receive a SwiftData `ModelContext` from the environment and present validation, errors, confirmations, or navigation.

### ViewModels

`ViewModels/` contains observable state and reusable business logic:

- `AuthenticationViewModel`: login, biometric login, in-memory session state, and logout.
- `StudentViewModel`: form validation, sorting, search/filter predicates, and profile summaries.
- `AttendanceViewModel`: selected date, save feedback, deduplication, and shared attendance calculations.
- `DashboardViewModel`: dashboard refresh and statistics.
- `StudentNoteViewModel`: note form validation, search/filtering, updates, and deletion.
- `ReportsViewModel`: date ranges, report aggregations, and export coordination.
- `SettingsViewModel`: local educator-name and biometric-preference settings.
- `CertificateViewModel`: PDF selection, validation, secure local storage, extraction, duplicate analysis, and certificate review persistence.

### Services

- `AuthenticationService`: validates the prototype username and password.
- `BiometricAuthenticationService`: checks LocalAuthentication capability and performs the device biometric policy.
- `DataService`: student/note CRUD and fetch operations, with validation.
- `AttendanceService`: date validation, same-day update-or-insert behavior, percentage calculation, optional remarks update, and deletion.
- `ReportExportService`: produces a PDF with UIKit's `UIGraphicsPDFRenderer` and writes it under the app's caches directory.
- `CertificateVerificationService`: computes SHA-256 fingerprints, compares certificate IDs and extracted metadata, performs conservative QR/text checks, and preserves `UNVERIFIED` when no trusted source is available.

### Persistence and app startup

`ModelContainerFactory` creates a persistent SwiftData `ModelContainer` for the five model types, including certificates and audit entries. `ClassroomAttendanceApp` injects the container and the observable authentication model into the environment. If container creation fails, the app displays a persistence-unavailable screen rather than entering the normal app flow.

`RootView` shows `LoginView` until `AuthenticationViewModel.isAuthenticated` is true; it then shows `MainTabView`. Logout clears the in-memory authentication state and returns the root view to login. It does not delete classroom records.

## Navigation

`MainTabView` owns six independent `NavigationStack`s: Today (dashboard), Students, Attendance, Reports, Certificates, and Settings. Student profiles link to attendance history and notes; the dashboard offers quick actions and recent-note navigation.

## Calculation policy

Attendance percentages are calculated as present records divided by recorded Present, Absent, and Late entries, rounded to the nearest integer. Unmarked days are not in the denominator. Shared calculation helpers in `AttendanceViewModel` are reused for dashboard and report statistics. Report range filtering normalizes dates with `Calendar`, uses an inclusive start and end day, restricts entries to currently enrolled students, and keeps at most one record per student and calendar day.

## Architectural limitations

- The application is MVVM-style, but some SwiftUI form/detail actions invoke `DataService` directly.
- Authentication is a local demonstration gate, not server-backed identity or production authorization.
- Educator profile preferences are in `UserDefaults`; there is no educator SwiftData model.
- No explicit SwiftData migration/versioning policy is present.
