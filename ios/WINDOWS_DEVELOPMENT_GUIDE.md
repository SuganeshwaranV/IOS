# Windows development guide

## What can be done on Windows

This workspace can be used to inspect and edit the Swift source and documentation in VS Code. The project is a native iOS/Xcode project; Windows does not provide Apple's Xcode build system, iOS SDK, Simulator, code signing tools, or XCTest runner.

The current workspace inventory contains:

- `ClassroomAttendance.xcodeproj/project.pbxproj` and the shared `ClassroomAttendance` scheme.
- 59 app Swift files and one XCTest Swift file (60 Swift files total).
- SwiftData models, asset catalog and configured app icon.
- README and documentation.

The Xcode project uses file-system-synchronized groups, so source files in the configured app/test folders are discovered by Xcode. Keep new app files under `ClassroomAttendance/` and new test files under `ClassroomAttendanceTests/`.

## Open the workspace in VS Code

1. Open the complete project root folder, the folder containing `ClassroomAttendance.xcodeproj`.
2. Keep the `.xcodeproj`, `ClassroomAttendance/`, and `ClassroomAttendanceTests/` together. Opening only the `ClassroomAttendance/` source folder hides project and test configuration.
3. Use VS Code for editing and repository/documentation review. The Problems panel can surface editor diagnostics when a suitable Swift language service is available; it is not a substitute for compiling with Xcode.
4. Do not report a successful iOS build or passing XCTest suite from editor diagnostics alone.

## What cannot be verified here

The Windows environment cannot natively:

- Compile against the iOS SDK or build the `.app`.
- Run an iOS Simulator or install onto an iPhone/iPad.
- Execute the Xcode XCTest target.
- Validate code signing, provisioning, generated Info.plist behavior, or Face ID / Touch ID interactions on-device.

The latest VS Code Problems scan reported no errors. That is a static editor result only. Native build and runtime testing remain outstanding; see [the readiness report](PROJECT_READINESS_REPORT.md).

## Transfer the complete project to a Mac

1. Close editors or tools that may still be writing project files.
2. Copy or archive the complete project root (the folder containing the `.xcodeproj`), not just the Swift source folder.
3. Include:
   - `ClassroomAttendance.xcodeproj/`
   - `ClassroomAttendance/`
   - `ClassroomAttendanceTests/`
   - `README.md`, `.gitignore`, and documentation files
4. Transfer using a trusted USB drive, private network share, or approved cloud storage. Avoid sending student records or credentials to a third party. The source project should not contain the app's sandbox database; local app data resides in the installed app's container.
5. On the Mac, extract/copy to a writable local folder (for example, `~/Projects/ClassroomAttendance`). Avoid building directly inside a cloud-synchronized folder if sync conflicts are possible.
6. Confirm that `ClassroomAttendance.xcodeproj/project.pbxproj` and `ClassroomAttendance.xcodeproj/xcshareddata/xcschemes/ClassroomAttendance.xcscheme` are present.
7. Open the project as described in the [Mac/Xcode build guide](MAC_XCODE_BUILD_GUIDE.md).

Do not transfer generated `DerivedData`, `.xcresult`, `.xcarchive`, or Xcode user-state files. The root `.gitignore` excludes these common outputs.

## Existing configuration notes

- Minimum iOS deployment target: 17.0.
- Swift language version: 5.0.
- Xcode project metadata: Xcode 16.
- Bundle identifier: `com.example.ClassroomAttendance` (placeholder; change for an owned app/device distribution).
- App display name and Face ID usage text are generated from build settings; there is no standalone source `Info.plist`.
- App icon catalog: `ClassroomAttendance/Assets.xcassets/AppIcon.appiconset`.
- No third-party package manifest or dependency is declared.

## Before handing off

- Keep all `.swift`, `.xcassets`, `.json`, `.pbxproj`, and `.xcscheme` source/configuration files.
- Do not remove the test target or shared scheme.
- Do not store production credentials, certificates, provisioning profiles, or private keys in the project.
- Tell the Mac/Xcode tester that native compilation and test execution have not yet been performed.
- See [Known issues](KNOWN_ISSUES.md) for functionality and verification gaps.
