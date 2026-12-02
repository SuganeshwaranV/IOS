import CryptoKit
import CoreImage
import Foundation
import PDFKit
import Vision
import UIKit

struct CertificateExtraction: Equatable {
    var studentName = ""
    var certificateID = ""
    var organization = ""
    var eventTitle = ""
    var issueDate: Date?
    var text = ""
}

struct CertificateDuplicateResult {
    var exactMatch: Certificate? = nil
    var sameCertificateIDMatch: Certificate? = nil
    var possibleSimilarMatch: Certificate? = nil
}

struct CertificateVerificationResult {
    var status: CertificateVerificationStatus
    var reason: String
    var qrResult: String
    var signatureResult: String
    var issuerResult: String
}

enum CertificateVerificationError: LocalizedError {
    case invalidFileType, fileTooLarge, unreadablePDF, noStudent
    case missingRequiredField(String)

    var errorDescription: String? {
        switch self {
        case .invalidFileType: return "Only PDF certificates are accepted."
        case .fileTooLarge: return "The PDF must be 20 MB or smaller."
        case .unreadablePDF: return "The selected file could not be read as a PDF."
        case .noStudent: return "Select a student before uploading."
        case .missingRequiredField(let field): return "Enter a value for \(field)."
        }
    }
}

struct CertificateVerificationService {
    static let maximumFileSize: Int64 = 20 * 1024 * 1024

    func validate(url: URL) throws -> Data {
        guard url.pathExtension.lowercased() == "pdf" else { throw CertificateVerificationError.invalidFileType }
        let values = try url.resourceValues(forKeys: [.fileSizeKey])
        guard let size = values.fileSize, Int64(size) <= Self.maximumFileSize else { throw CertificateVerificationError.fileTooLarge }
        let data = try Data(contentsOf: url, options: [.mappedIfSafe])
        guard data.count <= Self.maximumFileSize, data.starts(with: Data("%PDF".utf8)), PDFDocument(data: data) != nil else { throw CertificateVerificationError.unreadablePDF }
        return data
    }

    func fingerprint(for data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    func storeOriginal(data: Data, id: UUID) throws -> URL {
        let directory = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true).appendingPathComponent("Certificates", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let destination = directory.appendingPathComponent("\(id.uuidString).pdf")
        try data.write(to: destination, options: [.completeFileProtection, .atomic])
        return destination
    }

    func extract(from data: Data) throws -> CertificateExtraction {
        guard let document = PDFDocument(data: data) else { throw CertificateVerificationError.unreadablePDF }
        var result = CertificateExtraction()
        var pageTexts: [String] = []
        for index in 0..<document.pageCount {
            let page = document.page(at: index)
            if let text = page?.string, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                pageTexts.append(text)
            } else if let image = page?.thumbnail(of: CGSize(width: 1600, height: 2200), for: .mediaBox).cgImage {
                let request = VNRecognizeTextRequest()
                request.recognitionLevel = .accurate
                let handler = VNImageRequestHandler(cgImage: image)
                try? handler.perform([request])
                pageTexts.append(request.results?.compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n") ?? "")
            }
        }
        let text = pageTexts.joined(separator: "\n")
        result.text = text
        let lines = text.split(whereSeparator: \.isNewline).map(String.init)
        result.studentName = value(after: ["student", "awarded to", "presented to"], in: lines)
        result.certificateID = value(after: ["certificate id", "certificate no", "credential id", "id:"], in: lines)
        result.organization = value(after: ["organization", "issued by", "issuer"], in: lines)
        result.eventTitle = value(after: ["event", "participation in"], in: lines)
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue)
        result.issueDate = detector?.firstMatch(in: text, options: [], range: NSRange(text.startIndex..., in: text))?.date
        return result
    }

    func scanQRCode(from data: Data) -> String {
        guard let document = PDFDocument(data: data) else { return "Unavailable: PDF could not be rendered" }
        let request = VNDetectBarcodesRequest()
        request.symbologies = [.qr]
        for index in 0..<document.pageCount {
            guard let page = document.page(at: index), let image = page.thumbnail(of: CGSize(width: 1600, height: 2200), for: .mediaBox).cgImage else { continue }
            let handler = VNImageRequestHandler(cgImage: image)
            try? handler.perform([request])
            if let payload = request.results?.first?.payloadString, let url = URL(string: payload), url.scheme == "https" {
                return "Detected HTTPS URL: \(url.absoluteString). Issuer response still required."
            }
        }
        return "No valid HTTPS QR URL detected"
    }

    func compare(_ certificate: Certificate, against existing: [Certificate]) -> CertificateDuplicateResult {
        let exact = existing.first { $0.id != certificate.id && $0.sha256Fingerprint == certificate.sha256Fingerprint }
        let idMatch = certificate.certificateID.isEmpty ? nil : existing.first { $0.id != certificate.id && !$0.certificateID.isEmpty && $0.certificateID.caseInsensitiveCompare(certificate.certificateID) == .orderedSame }
        let similar = existing.first { $0.id != certificate.id && !certificate.extractedText.isEmpty && $0.extractedText == certificate.extractedText && $0.organization.caseInsensitiveCompare(certificate.organization) == .orderedSame }
        return CertificateDuplicateResult(exactMatch: exact, sameCertificateIDMatch: idMatch, possibleSimilarMatch: similar)
    }

    func verify(_ certificate: Certificate, duplicate: CertificateDuplicateResult, student: Student) -> CertificateVerificationResult {
        if duplicate.exactMatch != nil { return .init(status: .duplicate, reason: "The SHA-256 fingerprint exactly matches a previous submission.", qrResult: "Not checked", signatureResult: "Not checked", issuerResult: "Unavailable") }
        if duplicate.sameCertificateIDMatch != nil { return .init(status: .possibleDuplicate, reason: "Possible duplicate: the certificate ID matches another submission. A different hash does not prove originality; teacher review is required.", qrResult: "Not checked", signatureResult: "Not checked", issuerResult: "Unavailable") }
        if duplicate.possibleSimilarMatch != nil { return .init(status: .possibleDuplicate, reason: "Possible duplicate: extracted content and organization match another submission; teacher review is required.", qrResult: "Not checked", signatureResult: "Not checked", issuerResult: "Unavailable") }
        if !certificate.extractedStudentName.isEmpty && !certificate.extractedStudentName.localizedCaseInsensitiveContains(student.fullName) { return .init(status: .suspicious, reason: "Extracted student information does not match the selected student.", qrResult: "Not checked", signatureResult: "Not checked", issuerResult: "Unavailable") }
        return .init(status: .unverified, reason: "No trusted issuer verification source or validated digital signature is available.", qrResult: "Not checked", signatureResult: "Not checked", issuerResult: "Unavailable")
    }

    func digitalSignatureResult(for _: Data) -> String { "Unavailable: trusted signature validation is not configured" }

    private func value(after labels: [String], in lines: [String]) -> String {
        for line in lines {
            let lower = line.lowercased()
            guard let label = labels.first(where: { lower.contains($0) }), let range = lower.range(of: label) else { continue }
            let suffixStart = line.index(line.startIndex, offsetBy: lower.distance(from: lower.startIndex, to: range.upperBound))
            let value = String(line[suffixStart...]).trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: ":-")))
            if !value.isEmpty { return String(value) }
        }
        return ""
    }
}
