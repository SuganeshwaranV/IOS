# Bug report

**Date:** 2026-11-30
**Scope:** Static audit and source-level fixes; no native runtime available.

## Fixed

### BUG-001 — Document-picker security scope ended before upload

- **Status:** BLOCKED
- **Location:** ClassroomAttendance/ViewModels/CertificateViewModel.swift
- **Root cause:** The file importer stopped the security-scoped resource after loading metadata/OCR, while the actual upload later attempted to read the external URL again.
- **Fix:** Validated PDF bytes are retained in the view model and used for storage, hashing, and verification. The original filename is retained separately.
- **Verification:** Static inspection and git diff --check; native execution blocked.

### BUG-002 — Extracted certificate ID was not persisted

- **Status:** BLOCKED
- **Location:** ClassroomAttendance/ViewModels/CertificateViewModel.swift
- **Root cause:** The certificate initializer omitted the extracted/manual certificate ID, so same-ID duplicate detection could not use the uploaded value.
- **Fix:** Pass the corrected extraction.certificateID into the Certificate model.
- **Verification:** Static inspection; native execution blocked.

### BUG-003 — Duplicate match type was not visible to reviewers

- **Status:** BLOCKED
- **Location:** ClassroomAttendance/Models/Certificate.swift; ClassroomAttendance/ViewModels/CertificateViewModel.swift; ClassroomAttendance/Views/Certificates/CertificateViews.swift
- **Root cause:** The model and detail view only exposed exact-match/no-exact-match text, so a same-ID or similar-content match was not clearly distinguishable.
- **Fix:** Added persisted duplicate-match information and explicit possible-duplicate reasons for certificate IDs and similar content.
- **Verification:** Static inspection; native execution blocked.

### BUG-004 — Teacher review persistence errors were swallowed

- **Status:** BLOCKED
- **Location:** ClassroomAttendance/Views/Certificates/CertificateViews.swift
- **Root cause:** Review actions used try? and dismissed without reporting a save failure.
- **Fix:** Added required-reason validation and visible persistence error handling.
- **Verification:** Static inspection; native execution blocked.

## Remaining risks

- **NOT IMPLEMENTED:** No trusted issuer API or public-key/signature policy is configured.
- No native compiler run has verified SwiftUI, SwiftData, PDFKit, Vision, or Observation integration.
- The prototype login uses hardcoded credentials and is not production authorization.
- **NOT TESTED:** SwiftData schema migration behavior has not been defined or exercised.

No runtime failures are reported because no runtime test was executed.
