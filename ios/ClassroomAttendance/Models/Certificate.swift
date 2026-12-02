import Foundation
import SwiftData

enum CertificateVerificationStatus: String, Codable, CaseIterable, Identifiable {
    case verified = "VERIFIED"
    case duplicate = "DUPLICATE"
    case possibleDuplicate = "POSSIBLE DUPLICATE"
    case suspicious = "SUSPICIOUS"
    case unverified = "UNVERIFIED"
    var id: String { rawValue }
}

@Model
final class Certificate {
    @Attribute(.unique) var id: UUID
    var title: String
    var eventName: String
    var organization: String
    var issueDate: Date?
    var uploadDate: Date
    var filePath: String
    var originalFileName: String
    var fileSize: Int64
    var sha256Fingerprint: String
    var certificateID: String
    var extractedStudentName: String
    var extractedEventTitle: String
    var extractedOrganization: String
    var extractedIssueDate: Date?
    var extractedText: String
    var statusRawValue: String
    var statusReason: String
    var duplicateMatchInformation: String
    var qrVerificationResult: String
    var digitalSignatureResult: String
    var issuerVerificationResult: String
    var teacherReviewNotes: String
    var teacherDecisionReason: String
    var student: Student?

    var status: CertificateVerificationStatus {
        get { CertificateVerificationStatus(rawValue: statusRawValue) ?? .unverified }
        set { statusRawValue = newValue.rawValue }
    }

    init(title: String, eventName: String, organization: String, issueDate: Date?, filePath: String, originalFileName: String, fileSize: Int64, sha256Fingerprint: String, student: Student, certificateID: String = "", extractedStudentName: String = "", extractedEventTitle: String = "", extractedOrganization: String = "", extractedIssueDate: Date? = nil, extractedText: String = "") {
        self.id = UUID()
        self.title = title
        self.eventName = eventName
        self.organization = organization
        self.issueDate = issueDate
        self.uploadDate = .now
        self.filePath = filePath
        self.originalFileName = originalFileName
        self.fileSize = fileSize
        self.sha256Fingerprint = sha256Fingerprint
        self.certificateID = certificateID
        self.extractedStudentName = extractedStudentName
        self.extractedEventTitle = extractedEventTitle
        self.extractedOrganization = extractedOrganization
        self.extractedIssueDate = extractedIssueDate
        self.extractedText = extractedText
        self.statusRawValue = CertificateVerificationStatus.unverified.rawValue
        self.statusReason = "No trusted issuer verification source has been provided. Manual review is required."
        self.duplicateMatchInformation = "No duplicate match"
        self.qrVerificationResult = "Not checked"
        self.digitalSignatureResult = "Not checked"
        self.issuerVerificationResult = "Unavailable"
        self.teacherReviewNotes = ""
        self.teacherDecisionReason = ""
        self.student = student
    }
}

@Model
final class CertificateAuditEntry {
    @Attribute(.unique) var id: UUID
    var certificateID: UUID
    var action: String
    var reason: String
    var createdAt: Date

    init(certificateID: UUID, action: String, reason: String, createdAt: Date = .now) {
        self.id = UUID()
        self.certificateID = certificateID
        self.action = action
        self.reason = reason
        self.createdAt = createdAt
    }
}
