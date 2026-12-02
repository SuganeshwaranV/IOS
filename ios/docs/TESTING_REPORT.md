# Testing report

**Date:** 2026-11-30
**Environment:** Windows + VS Code. Xcode, Swift, swiftc, and xcodebuild are unavailable.

## Executive result

Native compilation, XCTest execution, simulator execution, UI testing, accessibility testing, biometric testing, and persistent-restart testing are **BLOCKED** until this project is opened on macOS with Xcode. No test is claimed as passed.

Static source inspection completed. The project contains 29 XCTest methods across two test source files, but zero XCTest methods were executed in this environment.

## Status summary

| Metric | Result |
|---|---:|
| Test cases authored | 29 XCTest methods, plus manual scenarios below |
| Executed | 0 |
| PASS | 0 |
| FAIL | 0 |
| BLOCKED | 29 XCTest methods and native/manual scenarios |
| NOT TESTED | Native build, simulator, UI, persistence restart, accessibility |
| NOT IMPLEMENTED | Trusted issuer API adapter and trusted PDF signature validation |

## Audit

- SwiftUI, SwiftData, LocalAuthentication, PDFKit, CryptoKit, Vision, Swift Charts, UIKit PDF export, and XCTest references were inspected.
- The Xcode project uses iOS 17, Swift 5, Xcode 16 project metadata, synchronized source groups, and a shared app/test scheme.
- No Swift Package Manager, CocoaPods, or third-party dependency manifest was found.
- The certificate module is present in the SwiftData container and test containers.
- The existing MVVM-style organization and navigation were preserved.

## Test matrix

| Area | Expected | Evidence available | Status |
|---|---|---|---|
| Login and logout | Valid login succeeds; invalid/empty input fails; logout protects tabs | XCTest source inspected | BLOCKED |
| Biometrics | Availability, success, failure, cancellation, fallback | LocalAuthentication code and XCTest source inspected | BLOCKED |
| Student CRUD | Validation, duplicate roll IDs, relationships, delete cascade | XCTest source inspected | BLOCKED |
| Attendance | Present/Absent/Late, same-day update, future-date rejection, percentages | XCTest source inspected | BLOCKED |
| Participation notes | Validation, student/category selection, CRUD, search/filter | XCTest source inspected | BLOCKED |
| Reports | Date ranges, summaries, charts, PDF data | XCTest source inspected | BLOCKED |
| Certificate PDF upload | PDF type, size, corrupt/missing file handling | Service and upload flow statically inspected | BLOCKED |
| Certificate duplicate detection | Same hash, same certificate ID, similar metadata/text | Unit test source authored | BLOCKED |
| Certificate extraction | PDFKit text, Vision OCR fallback, manual correction | Service and upload flow statically inspected | BLOCKED |
| QR verification | HTTPS QR detection; no authenticity claim from appearance alone | Vision QR code path statically inspected | BLOCKED |
| Issuer verification | Trusted issuer response required | No issuer adapter configured | NOT IMPLEMENTED |
| Digital signature | Trusted chain/signature validation | Explicitly reports unavailable | NOT IMPLEMENTED |
| Certificate statuses | VERIFIED, DUPLICATE, POSSIBLE DUPLICATE, SUSPICIOUS, UNVERIFIED with reasons | Model/service/review flow statically inspected | BLOCKED |
| Persistence restart | Records survive termination and relaunch | Persistent container inspected; no run possible | BLOCKED |
| UI/navigation | Tabs, forms, sheets, lists, detail/review flows | Source inspected; no simulator | BLOCKED |
| Accessibility/layout | VoiceOver, Dynamic Type, keyboard, dark theme | No Apple runtime available | NOT TESTED |

## Certificate scenarios required on macOS

Run valid, unsupported, oversized, corrupted, and missing-file uploads; identical PDF twice; modified PDF; same certificate ID with a different hash; OCR mismatch; missing information; valid/invalid/unavailable QR URL; trusted/invalid/modified/unsigned/untrusted signatures; manual review and audit history.

## Required native command

    xcodebuild -project ClassroomAttendance.xcodeproj -scheme ClassroomAttendance -destination 'platform=iOS Simulator,name=iPhone 16' test

Replace the simulator name with one installed in Xcode and record the actual result.

## XCTest execution ledger

All 29 methods were reviewed in source. None were executed in this Windows environment; each is therefore BLOCKED, with source inspection as the only evidence.

| Test method | Actual execution status | Evidence |
|---|---|---|
| testAuthenticationServiceAcceptsPrototypeCredentialsOnly | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testAuthenticationViewModelLoginLogoutAndFreshSessionState | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testLogoutPreservesStudentDataAndAllowsAnotherLogin | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testSettingsProfilePersistsAndBiometricPreferenceRespectsAvailability | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testDataServiceRejectsDuplicateRollIDsIgnoringCase | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testDataServiceRejectsMissingRequiredStudentFields | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testAttendancePercentageHandlesEmptyAndPartialAttendance | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testReportDatePresetsAndCustomRangeValidationUseCalendarDays | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testReportSummariesChartsAndPerformanceUseUniqueCalendarDayRecords | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testReportPDFExportProducesPDFDocumentData | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testDashboardStatisticsAreBasedOnRecordedStatuses | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testTodayDashboardStatisticsExcludeOtherDaysAndAvoidDuplicateStudents | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testTodayDashboardStatisticsAreZeroSafeWithNoStudents | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testDashboardRefreshLoadsPersistedDataAndReflectsLaterChanges | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testAttendanceMarkingUpdatesRatherThanDuplicatesSameDayRecord | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testAttendanceViewModelChangesExistingSelectedDayRecordAndReportsSuccess | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testAttendanceServiceRejectsFutureDates | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testAttendanceHistoryDeduplicatesDaysAndUsesRecordedDayPercentage | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testStudentCanBeCreatedEditedAndDeletedWithRelatedRecords | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testNotesAndAttendanceCanBeUpdatedFetchedAndDeleted | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testStudentNoteViewModelValidatesRequiredFieldsAndPreselectsStudent | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testStudentNoteViewModelSavesAndEditsTheExistingNote | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testStudentNoteViewModelSearchesAndFiltersNewestFirst | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testStudentSearchMatchesNameAndRollIDAndHonorsFilters | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testStudentViewModelCombinesSearchGroupAndAttendanceFilters | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testStudentFormValidationReportsEachRequiredField | BLOCKED | Present in AppLogicTests.swift; no XCTest runner |
| testSHA256IsStableAndDifferentContentHasDifferentFingerprint | BLOCKED | Present in CertificateVerificationTests.swift; no XCTest runner |
| testDuplicateChecksDistinguishExactFileAndSameCertificateID | BLOCKED | Present in CertificateVerificationTests.swift; no XCTest runner |
| testNoTrustedSourceRemainsUnverified | BLOCKED | Present in CertificateVerificationTests.swift; no XCTest runner |
