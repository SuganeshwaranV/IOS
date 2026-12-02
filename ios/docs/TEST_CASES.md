# Test cases

Status meanings: PASS means executed and passed; FAIL means executed and failed; BLOCKED means execution requires macOS/Xcode or device capability; NOT TESTED means not executed; NOT IMPLEMENTED means the feature is not configured.

| ID | Scenario | Expected result | Status |
|---|---|---|---|
| AUTH-001 | Valid educator login | Protected tabs become available | BLOCKED |
| AUTH-002 | Invalid/empty credentials | Useful error; protected tabs remain unavailable | BLOCKED |
| AUTH-003 | Logout | Session closes and records remain | BLOCKED |
| BIO-001 | Biometric success/failure/cancel/fallback | Correct state and manual fallback | BLOCKED |
| STUD-001 | Add/edit/delete student | Valid data persists; related records handled | BLOCKED |
| STUD-002 | Blank and duplicate roll ID | Save prevented with useful validation | BLOCKED |
| ATT-001 | Mark Present/Absent/Late | Status and counts update | BLOCKED |
| ATT-002 | Mark same student/date twice | Existing record updates, no duplicate | BLOCKED |
| NOTE-001 | Add/edit/delete/filter note | Student relationship and validation preserved | BLOCKED |
| RPT-001 | Date ranges, summaries, charts, PDF export | Values match stored records | BLOCKED |
| CERT-001 | Valid PDF upload | Original stored privately and metadata saved | BLOCKED |
| CERT-002 | Unsupported, oversized, corrupt, missing file | Upload rejected safely | BLOCKED |
| CERT-003 | Same PDF twice | Same SHA-256; second record DUPLICATE | BLOCKED |
| CERT-004 | Same certificate ID, different PDF | Possible duplicate requiring review; stored verification status is POSSIBLE DUPLICATE; different hash is not originality proof | BLOCKED |
| CERT-005 | Modified PDF | Different hash; no automatic authenticity claim | BLOCKED |
| CERT-006 | Text extraction/OCR/manual correction | Fields are editable and associated with selected student | BLOCKED |
| CERT-007 | QR HTTPS, invalid, unrelated, unavailable, absent | Result recorded; no authenticity from QR appearance alone | BLOCKED |
| CERT-008 | Trusted issuer response | VERIFIED only after trusted response | NOT IMPLEMENTED |
| CERT-009 | Valid/invalid/modified/unsigned/untrusted signature | Trusted validator determines result | NOT IMPLEMENTED |
| CERT-010 | Teacher approve/reject | Decision reason and audit entry recorded; approval remains UNVERIFIED without trusted evidence | BLOCKED |
| PERSIST-001 | Terminate/relaunch | Records survive and relationships remain valid | BLOCKED |
| UI-001 | Tabs, navigation, forms, dark theme, accessibility | No layout/interaction defects | NOT TESTED |
