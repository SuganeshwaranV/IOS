# Mac/Xcode build and validation guide

This is a handoff procedure for the existing project. It is not evidence that a native build or test has passed.

## Required software

- A Mac compatible with the installed Xcode.
- Xcode 16 or newer, with an iOS 17 or newer simulator runtime installed.
- Xcode Command Line Tools.
- An Apple development team for physical-device signing.
- Optional: a physical iPhone/iPad for device and biometric validation.

Install Xcode from the Mac App Store or Apple Developer downloads. Open Xcode once, accept the license, install the requested iOS platform, then verify:

    xcode-select --install
    xcodebuild -version

## Open the project

1. Copy the complete project root, including ClassroomAttendance.xcodeproj, ClassroomAttendance, ClassroomAttendanceTests, assets, docs, and the shared scheme.
2. Open ClassroomAttendance.xcodeproj in Xcode.
3. Select the shared ClassroomAttendance scheme.
4. Select an iOS 17+ simulator such as iPhone 16.
5. Confirm the app target has iOS 17.0, Swift 5.0, generated Info.plist, AppIcon, and NSFaceIDUsageDescription.

The project uses file-system synchronized groups, so new Swift files under the app and test folders should be included automatically. Confirm both targets in the Project navigator before building.

## Signing configuration

The current bundle identifier is com.example.ClassroomAttendance, a placeholder. For a physical device:

1. Select the ClassroomAttendance app target.
2. Open Signing & Capabilities.
3. Select the Apple development team.
4. Replace the bundle identifier with one unique to the team.
5. Leave automatic signing enabled unless the team requires manual provisioning.
6. Select the device, trust it, and resolve any provisioning prompts.

Simulator builds do not establish physical-device signing readiness.

## Build and test commands

From the project root:

    xcodebuild -project ClassroomAttendance.xcodeproj -scheme ClassroomAttendance -destination 'generic/platform=iOS Simulator' build

    xcodebuild -project ClassroomAttendance.xcodeproj -scheme ClassroomAttendance -destination 'platform=iOS Simulator,name=iPhone 16' test

If iPhone 16 is not installed, list available destinations:

    xcodebuild -project ClassroomAttendance.xcodeproj -scheme ClassroomAttendance -showdestinations

Record the Xcode version, simulator runtime, build output, test count, passed count, failed count, and skipped count. Update the QA reports only with those actual results.

## Launch and smoke test

1. Run the app on the selected simulator.
2. Use the demo credentials only for development: educator / classroom123.
3. Confirm unauthorized launch shows the login screen.
4. Confirm successful login opens Today, Students, Attendance, Reports, Certificates, and Settings.
5. Log out and confirm protected tabs are no longer visible.
6. Add a controlled test student, edit it, search it, mark attendance, add a note, open reports, and delete the test data.

## Face ID and Touch ID

1. Sign in manually.
2. Open Settings and enable biometric login.
3. Log out.
4. For Face ID, use Simulator Features > Face ID > Enrolled.
5. Exercise Matching Face, Non-matching Face, Cancel, and unavailable/not-enrolled states.
6. Confirm manual username/password login remains available.
7. On a physical device, test the same flows after setting NSFaceIDUsageDescription and signing.

## Certificate PDF validation

Use isolated test PDFs and do not use real student information.

1. Open Certificates and upload a valid PDF.
2. Confirm file type and 20 MB validation.
3. Confirm extracted fields are editable before saving.
4. Confirm the selected student is required.
5. Upload the same PDF twice and verify the second record is DUPLICATE with the same SHA-256.
6. Change the PDF while keeping the same certificate ID and verify POSSIBLE DUPLICATE.
7. Use a student mismatch and verify SUSPICIOUS.
8. Use a PDF with no trusted issuer source and verify UNVERIFIED.
9. Confirm QR detection does not mark a certificate VERIFIED by itself.
10. Confirm teacher approval records a reason but leaves authenticity UNVERIFIED without trusted evidence.
11. Confirm deletion removes the private PDF and its audit entries.

Trusted issuer API verification and cryptographic PDF signature validation are NOT IMPLEMENTED and must not be reported as passing.

## SwiftData persistence

1. Add controlled student, attendance, note, and certificate records.
2. Terminate the app from the simulator.
3. Relaunch the app and confirm records and relationships remain.
4. Delete a student and confirm attendance, notes, certificates, and certificate audit entries are handled according to the intended cascade policy.
5. Repeat using the test target's in-memory containers for isolation.
6. If the schema changes, back up the test store and verify migration/recovery behavior before using production data.

## Navigation and reports

Exercise every tab, every toolbar add action, detail navigation, certificate verification and teacher review sheets, report date presets, custom date validation, PDF export/share, Settings, and logout. Verify back navigation and that sheets can be cancelled without saving.

## Common build issues

- Missing iOS SDK: install the matching iOS platform in Xcode Settings > Platforms.
- No simulator destination: create or install an iOS 17+ simulator and use showdestinations.
- Signing error: replace the placeholder bundle identifier and choose a development team.
- Missing new source file: confirm the synchronized source folder is inside the project root and reload the project.
- SwiftData model error: confirm every model, including Certificate and CertificateAuditEntry, is registered in ModelContainerFactory and test containers.
- Face ID prompt error: confirm NSFaceIDUsageDescription is present in generated app settings.
- Test discovery failure: select the ClassroomAttendance scheme, ensure the test target is enabled in the Test action, and rebuild the test target.
- Simulator stale data: erase simulator content only for isolated testing, then repeat the test with documented test data.

## Evidence policy

Do not mark a test PASS from source inspection alone. Use PASS only when the command or manual scenario actually executes successfully. Use BLOCKED for Windows-only limitations, NOT TESTED for scenarios not run, and NOT IMPLEMENTED for trusted verification capabilities that have not been built.
