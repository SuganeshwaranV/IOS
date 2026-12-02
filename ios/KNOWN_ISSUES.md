# Known issues and verification gaps

This list reflects source inspection and the available Windows workspace evidence. It does not imply that an unexecuted test failed.

## Build and platform verification

1. **Native build has not been run.** Xcode and the iOS SDK are unavailable in the Windows workspace. Compile on macOS and resolve any issues reported by Xcode.
2. **XCTest has not been executed.** VS Code test discovery did not find a registered test controller. Run the shared test scheme with Xcode and record the actual results.
3. **UI/device behavior is unverified.** Navigation, layouts, keyboard behavior, Dynamic Type, VoiceOver, Face ID/Touch ID, PDF share presentation, and app restart persistence need simulator/device checks.
4. **No genuine screenshots are available.** Capture the running app on an Apple simulator/device before adding images to submission materials.

## Authentication and account

5. **Prototype credentials are hardcoded.** `educator` / `classroom123` are for local demonstration, not production. There is no remote identity, credential vault, role-based access control, or production authorization.
6. **Session state is in memory.** Closing/relaunching requires logging in again; logout clears the session but intentionally preserves student records.
7. **Educator profile is lightweight.** Only a local display name and biometric preference are persisted in `UserDefaults`; the username/role are fixed prototype values and no educator account model exists.
8. **Biometric interaction remains untested.** The app checks availability, requires opt-in, and retains manual login, but actual success/failure/lockout behavior must be exercised on Apple platforms.

## Data and feature gaps

9. **Attendance remarks have no UI editor.** The model stores optional remarks and the attendance service can update them, but the attendance screens do not expose that operation.
10. **Relationships are optional on child models.** `AttendanceRecord.student` and `StudentNote.student` are optional inverse properties even though their initializers and normal forms require a student. Avoid inserting or mutating child models outside the service/form paths without setting the relationship.
11. **Duplicate attendance prevention is application-level.** The service updates a same-day record; the database does not define a compound unique constraint over student and date. Existing or externally inserted duplicates should be covered by tests and data repair if ever encountered.
12. **No explicit SwiftData migration plan exists.** Define and test schema-version migration before changing persisted model structure in a released app.
13. **Local-only data.** There is no cloud synchronization or application-managed backup. Confirm the intended device-backup and privacy policy before deployment.
14. **PDF export is implemented but not platform-verified.** The service generates PDF data and the view offers a share link, but file rendering/layout and sharing have not been confirmed in Xcode.

## Xcode distribution configuration

15. **Bundle identifier is a placeholder:** `com.example.ClassroomAttendance`. Replace it with an identifier controlled by the developer before physical-device signing or distribution.
16. **No development team is configured.** Automatic signing is enabled; select the appropriate team in Xcode for a physical device.
17. **App Store readiness has not been evaluated.** Signing, privacy disclosures, accessibility, device compatibility, release metadata, and production authentication remain to be addressed.

## Cleanup observations

- `Views/Students/NoteFormView.swift` currently has no source call sites. It was retained because it is a small compatibility wrapper and removing it is not needed for the handoff.
- An empty `ClassroomAttendance/ClassroomAttendance/` nested directory was observed. It contains no source files and was retained.
- No third-party package declarations or temporary debug statements were found in the inventoried source search.
