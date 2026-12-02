import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class CertificateViewModel {
    var title = ""
    var eventName = ""
    var organization = ""
    var issueDate = Date.now
    var selectedStudentID: UUID?
    var selectedFileURL: URL?
    private var selectedFileData: Data?
    var extraction = CertificateExtraction()
    var isBusy = false
    var errorMessage: String?
    private let service = CertificateVerificationService()

    func load(url: URL) {
        selectedFileURL = url
        do {
            let data = try service.validate(url: url)
            selectedFileData = data
            extraction = try service.extract(from: data)
            title = url.deletingPathExtension().lastPathComponent
            eventName = extraction.eventTitle
            organization = extraction.organization
            if let date = extraction.issueDate { issueDate = date }
        } catch {
            selectedFileURL = nil
            selectedFileData = nil
            errorMessage = error.localizedDescription
        }
    }

    func upload(students: [Student], certificates: [Certificate], in context: ModelContext) {
        guard let url = selectedFileURL else { errorMessage = "Select a PDF certificate."; return }
        errorMessage = nil
        guard let student = students.first(where: { $0.id == selectedStudentID }) else { errorMessage = CertificateVerificationError.noStudent.localizedDescription; return }
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { errorMessage = CertificateVerificationError.missingRequiredField("certificate title").localizedDescription; return }
        guard !eventName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { errorMessage = CertificateVerificationError.missingRequiredField("event name").localizedDescription; return }
        guard !organization.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { errorMessage = CertificateVerificationError.missingRequiredField("organization").localizedDescription; return }
        isBusy = true
        defer { isBusy = false }
        var storedURL: URL?
        do {
            let data: Data
            if let selectedFileData {
                data = selectedFileData
            } else {
                data = try service.validate(url: url)
            }
            let hash = service.fingerprint(for: data)
            let savedID = UUID()
            storedURL = try service.storeOriginal(data: data, id: savedID)
            let certificate = Certificate(title: title, eventName: eventName, organization: organization, issueDate: issueDate, filePath: storedURL?.path ?? "", originalFileName: url.lastPathComponent, fileSize: Int64(data.count), sha256Fingerprint: hash, student: student, certificateID: extraction.certificateID, extractedStudentName: extraction.studentName, extractedEventTitle: extraction.eventTitle, extractedOrganization: extraction.organization, extractedIssueDate: extraction.issueDate, extractedText: extraction.text)
            certificate.id = savedID
            let duplicate = service.compare(certificate, against: certificates)
            let result = service.verify(certificate, duplicate: duplicate, student: student)
            certificate.status = result.status
            certificate.statusReason = result.reason
            certificate.duplicateMatchInformation = duplicate.exactMatch != nil
                ? "Exact SHA-256 match: \(duplicate.exactMatch?.originalFileName ?? "previous submission")"
                : duplicate.sameCertificateIDMatch != nil
                    ? "Possible duplicate certificate ID: \(certificate.certificateID)"
                    : duplicate.possibleSimilarMatch != nil
                        ? "Possible similar certificate content"
                        : "No duplicate match"
            certificate.qrVerificationResult = service.scanQRCode(from: data)
            certificate.digitalSignatureResult = service.digitalSignatureResult(for: data)
            certificate.issuerVerificationResult = result.issuerResult
            context.insert(certificate)
            context.insert(CertificateAuditEntry(certificateID: certificate.id, action: "Uploaded", reason: result.reason))
            try context.save()
            selectedFileURL = nil
            selectedFileData = nil
        } catch {
            if let storedURL {
                try? FileManager.default.removeItem(at: storedURL)
            }
            errorMessage = error.localizedDescription
        }
    }

    func review(_ certificate: Certificate, decision: CertificateVerificationStatus, reason: String, in context: ModelContext) {
        certificate.status = decision
        certificate.teacherDecisionReason = reason
        certificate.statusReason = reason
        context.insert(CertificateAuditEntry(certificateID: certificate.id, action: "Teacher decision: \(decision.rawValue)", reason: reason))
        do {
            try context.save()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
