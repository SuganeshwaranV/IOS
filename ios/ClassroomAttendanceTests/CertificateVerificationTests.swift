import Foundation
import XCTest
@testable import ClassroomAttendance

final class CertificateVerificationTests: XCTestCase {
    func testSHA256IsStableAndDifferentContentHasDifferentFingerprint() {
        let service = CertificateVerificationService()
        XCTAssertEqual(service.fingerprint(for: Data("certificate".utf8)), service.fingerprint(for: Data("certificate".utf8)))
        XCTAssertNotEqual(service.fingerprint(for: Data("certificate".utf8)), service.fingerprint(for: Data("modified certificate".utf8)))
    }

    func testDuplicateChecksDistinguishExactFileAndSameCertificateID() {
        let student = Student(fullName: "Ari Shah", rollID: "A-1", subjectGroup: "Science")
        let first = Certificate(title: "Participation", eventName: "Science Fair", organization: "School", issueDate: .now, filePath: "/private/one.pdf", originalFileName: "one.pdf", fileSize: 10, sha256Fingerprint: "same", student: student, certificateID: "CERT-1")
        let sameFile = Certificate(title: "Participation", eventName: "Science Fair", organization: "School", issueDate: .now, filePath: "/private/two.pdf", originalFileName: "two.pdf", fileSize: 10, sha256Fingerprint: "same", student: student, certificateID: "CERT-1")
        let changedFile = Certificate(title: "Participation", eventName: "Science Fair", organization: "School", issueDate: .now, filePath: "/private/three.pdf", originalFileName: "three.pdf", fileSize: 11, sha256Fingerprint: "different", student: student, certificateID: "CERT-1")
        let service = CertificateVerificationService()

        XCTAssertNotNil(service.compare(sameFile, against: [first]).exactMatch)
        let changedResult = service.compare(changedFile, against: [first])
        XCTAssertNil(changedResult.exactMatch)
        XCTAssertNotNil(changedResult.sameCertificateIDMatch)
        let verification = service.verify(changedFile, duplicate: changedResult, student: student)
        XCTAssertEqual(verification.status, .possibleDuplicate)
        XCTAssertTrue(verification.reason.localizedCaseInsensitiveContains("possible duplicate"))
    }

    func testNoTrustedSourceRemainsUnverified() {
        let student = Student(fullName: "Ari Shah", rollID: "A-1", subjectGroup: "Science")
        let certificate = Certificate(title: "Participation", eventName: "Science Fair", organization: "School", issueDate: .now, filePath: "/private/one.pdf", originalFileName: "one.pdf", fileSize: 10, sha256Fingerprint: "hash", student: student, extractedStudentName: "Ari Shah")
        let result = CertificateVerificationService().verify(certificate, duplicate: CertificateDuplicateResult(), student: student)
        XCTAssertEqual(result.status, .unverified)
        XCTAssertTrue(result.reason.localizedCaseInsensitiveContains("trusted"))
    }
}
