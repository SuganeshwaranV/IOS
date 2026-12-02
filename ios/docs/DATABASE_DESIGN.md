# Database design

## Storage configuration

`ModelContainerFactory.make()` creates a persistent SwiftData container for `Student`, `AttendanceRecord`, and `StudentNote` using `ModelConfiguration(isStoredInMemoryOnly: false)`. The app uses the platform's app-container storage; it does not configure a custom database URL, cloud sync, or explicit migration plan.

The test source creates in-memory containers for isolated model/service tests. Those tests do not establish that data survives a real app termination and relaunch.

## Models

### Student

Defined in `ClassroomAttendance/Models/Student.swift`.

| Property | Swift type | Details |
|---|---|---|
| `id` | `UUID` | Unique SwiftData attribute; defaults to a new UUID. |
| `fullName` | `String` | Student's full name. |
| `rollID` | `String` | Unique SwiftData attribute; application validation also rejects case-insensitive duplicates after trimming whitespace. |
| `subjectGroup` | `String` | Class or subject group. |
| `enrollmentDate` | `Date` | Defaults to the current date. |
| `academicNotes` | `String` | Defaults to an empty string. |
| `createdAt` | `Date` | Defaults to the current date/time. |
| `updatedAt` | `Date` | Defaults to the current date/time; student updates refresh it. |
| `attendanceRecords` | `[AttendanceRecord]` | To-many inverse of `AttendanceRecord.student`; cascade delete. |
| `notes` | `[StudentNote]` | To-many inverse of `StudentNote.student`; cascade delete. |

### AttendanceRecord

Defined in `ClassroomAttendance/Models/AttendanceRecord.swift`.

| Property | Swift type | Details |
|---|---|---|
| `id` | `UUID` | Unique SwiftData attribute; defaults to a new UUID. |
| `student` | `Student?` | Optional to-one inverse relationship; the initializer requires a student. |
| `date` | `Date` | Normalized to `Calendar.current.startOfDay(for:)` when initialized. |
| `status` | `AttendanceStatus` | `Present`, `Absent`, or `Late`; the enum is `Codable`. |
| `remarks` | `String?` | Optional. A service method can update remarks, but the current attendance UI does not expose an editor. |

The application-level attendance service looks up the student's records and updates the existing same-calendar-day record instead of inserting another. This is application logic, not a SwiftData compound uniqueness constraint.

### StudentNote

Defined in `ClassroomAttendance/Models/StudentNote.swift`.

| Property | Swift type | Details |
|---|---|---|
| `id` | `UUID` | Unique SwiftData attribute; defaults to a new UUID. |
| `student` | `Student?` | Optional to-one inverse relationship; the initializer requires a student. |
| `title` | `String` | Required by form/service validation. |
| `description` | `String` | Required by form/service validation. |
| `category` | `String` | Stores the selected category's raw string value. |
| `createdAt` | `Date` | Defaults to the current date/time; can be edited in the note form. |

Supported `StudentNoteCategory` raw values are Academic Progress, Classroom Participation, Behaviour, Improvement, and General Observation. The category is persisted as a `String`, not as an enum-typed stored property.

## Relationships

```mermaid
erDiagram
    STUDENT ||--o{ ATTENDANCE_RECORD : "owns; cascade delete"
    STUDENT ||--o{ STUDENT_NOTE : "owns; cascade delete"

    STUDENT {
        UUID id PK
        string fullName
        string rollID UK
        string subjectGroup
        date enrollmentDate
        string academicNotes
        date createdAt
        date updatedAt
    }

    ATTENDANCE_RECORD {
        UUID id PK
        UUID student FK "optional inverse"
        date date
        string status
        string remarks "optional"
    }

    STUDENT_NOTE {
        UUID id PK
        UUID student FK "optional inverse"
        string title
        string description
        string category
        date createdAt
    }
```

Deleting a `Student` uses cascade delete for its attendance records and notes. This avoids retaining child records through the normal student deletion path. The relationship properties are optional on the child models, so the data layer still relies on correctly associating children during writes.

## Constraints and integrity

- Student IDs, roll IDs, attendance IDs, and note IDs have SwiftData `.unique` attributes.
- `DataService.saveStudent` trims required fields and compares roll IDs case-insensitively before saving.
- `AttendanceService.mark` disallows future dates and updates an existing same-day record for the student.
- Note creation/update validates non-empty title and description; the note form also requires a selected student.
- Deleting a student cascades to its records and notes.
- No production educator/account model is stored in this database.
