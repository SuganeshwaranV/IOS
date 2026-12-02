import SwiftData
import SwiftUI
import UniformTypeIdentifiers

struct CertificateListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Certificate.uploadDate, order: .reverse) private var certificates: [Certificate]
    @Query private var auditEntries: [CertificateAuditEntry]
    @State private var showingUpload = false

    var body: some View {
        Group {
            if certificates.isEmpty {
                EmptyStateView(symbol: "checkmark.seal", title: "No certificates", message: "Upload a PDF participation certificate to begin verification.")
            } else {
                List(certificates) { certificate in
                    NavigationLink { CertificateDetailView(certificate: certificate) } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(certificate.title).font(.headline)
                                Spacer()
                                Text(certificate.status.rawValue).font(.caption.bold()).foregroundStyle(statusColor(certificate.status))
                            }
                            Text(certificate.student?.fullName ?? "Student unavailable").font(.subheadline)
                            Text("\(certificate.organization) • \(certificate.uploadDate.formatted(date: .abbreviated, time: .omitted))")
                                .font(.caption).foregroundStyle(AppColors.secondaryText)
                        }
                        .padding(.vertical, 5)
                    }
                    .listRowBackground(Color.clear)
                }
                .onDelete(perform: delete)
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .padding(.horizontal, 16)
        .navigationTitle("Certificates")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingUpload = true } label: { Label("Upload certificate", systemImage: "plus") }
            }
        }
        .sheet(isPresented: $showingUpload) { NavigationStack { CertificateUploadView() } }
        .appScreenBackground()
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            let certificate = certificates[index]
            try? FileManager.default.removeItem(atPath: certificate.filePath)
            for entry in auditEntries where entry.certificateID == certificate.id {
                modelContext.delete(entry)
            }
            modelContext.delete(certificate)
        }
        try? modelContext.save()
    }

    private func statusColor(_ status: CertificateVerificationStatus) -> Color {
        switch status {
        case .verified: return .green
        case .duplicate: return .orange
        case .possibleDuplicate: return .yellow
        case .suspicious: return .red
        case .unverified: return AppColors.secondaryText
        }
    }
}

struct CertificateUploadView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Student.fullName) private var students: [Student]
    @Query private var certificates: [Certificate]
    @State private var viewModel = CertificateViewModel()
    @State private var showingImporter = false

    var body: some View {
        @Bindable var form = viewModel
        Form {
            Section("PDF file") {
                Button { showingImporter = true } label: {
                    Label(viewModel.selectedFileURL?.lastPathComponent ?? "Choose PDF", systemImage: "doc.badge.plus")
                }
                if let error = viewModel.errorMessage { Text(error).foregroundStyle(AppColors.error).font(.footnote) }
                Text("PDF only • maximum 20 MB • the original is stored privately on this device.")
                    .font(.caption).foregroundStyle(AppColors.secondaryText)
            }
            Section("Certificate details") {
                TextField("Certificate title", text: $form.title)
                TextField("Event name", text: $form.eventName)
                TextField("Issuing organization", text: $form.organization)
                DatePicker("Issue date", selection: $form.issueDate, displayedComponents: .date)
            }
            Section("Student") {
                Picker("Student", selection: $form.selectedStudentID) {
                    Text("Select student").tag(UUID?.none)
                    ForEach(students) { student in Text(student.fullName).tag(Optional(student.id)) }
                }
            }
            if !viewModel.extraction.text.isEmpty {
                Section("Extracted information — review before saving") {
                    TextField("Extracted student name", text: $form.extraction.studentName)
                    TextField("Extracted certificate ID", text: $form.extraction.certificateID)
                    TextField("Extracted event", text: $form.extraction.eventTitle)
                    TextField("Extracted organization", text: $form.extraction.organization)
                }
            }
            Section {
                Button("Save and verify") { viewModel.upload(students: students, certificates: certificates, in: modelContext); if viewModel.errorMessage == nil { dismiss() } }
                    .disabled(viewModel.selectedFileURL == nil || viewModel.isBusy)
            }
        }
        .navigationTitle("Upload certificate")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } } }
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.pdf], allowsMultipleSelection: false) { result in
            if case .success(let urls) = result, let url = urls.first {
                guard url.startAccessingSecurityScopedResource() else { viewModel.errorMessage = "The selected file could not be accessed."; return }
                defer { url.stopAccessingSecurityScopedResource() }
                viewModel.load(url: url)
            }
        }
    }
}

struct CertificateDetailView: View {
    @Environment(\.modelContext) private var modelContext
    let certificate: Certificate
    @State private var showingReview = false

    var body: some View {
        List {
            Section("Submission") {
                value("Student", certificate.student?.fullName ?? "Unavailable")
                value("Title", certificate.title)
                value("Organization", certificate.organization)
                value("Uploaded", certificate.uploadDate.formatted(date: .abbreviated, time: .shortened))
                value("Status", certificate.status.rawValue)
                value("Reason", certificate.statusReason)
            }
            Section("Integrity") {
                value("SHA-256", certificate.sha256Fingerprint)
                value("File", "\(certificate.originalFileName) (\(ByteCountFormatter.string(fromByteCount: certificate.fileSize, countStyle: .file)))")
                value("Duplicate match", certificate.duplicateMatchInformation)
            }
            Section("Verification checks") {
                value("QR", certificate.qrVerificationResult)
                value("Issuer", certificate.issuerVerificationResult)
                value("Digital signature", certificate.digitalSignatureResult)
                value("Student match", certificate.extractedStudentName.isEmpty ? "Missing extracted student name" : certificate.extractedStudentName)
                NavigationLink("Open verification report") {
                    CertificateVerificationView(certificate: certificate)
                }
            }
            Section("Teacher review") {
                TextField("Review notes", text: Binding(get: { certificate.teacherReviewNotes }, set: { certificate.teacherReviewNotes = $0 }), axis: .vertical)
                if !certificate.teacherDecisionReason.isEmpty { value("Decision", certificate.teacherDecisionReason) }
                Button("Open teacher review") { showingReview = true }
            }
        }
        .scrollContentBackground(.hidden)
        .navigationTitle("Certificate")
        .sheet(isPresented: $showingReview) { NavigationStack { CertificateReviewView(certificate: certificate) } }
        .onDisappear { try? modelContext.save() }
        .appScreenBackground()
    }

    private func value(_ label: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(.caption).foregroundStyle(AppColors.secondaryText)
            Text(text).textSelection(.enabled)
        }
    }
}

struct CertificateVerificationView: View {
    let certificate: Certificate
    var body: some View {
        List {
            Section("Verification status") {
                Text(certificate.status.rawValue).font(.title3.bold())
                Text(certificate.statusReason)
            }
            Section("Independent checks") {
                Label(certificate.qrVerificationResult, systemImage: "qrcode")
                Label(certificate.issuerVerificationResult, systemImage: "building.2")
                Label(certificate.digitalSignatureResult, systemImage: "signature")
                Label("SHA-256: \(certificate.sha256Fingerprint)", systemImage: "number")
            }
            Section {
                Text("OCR, metadata, QR appearance, matching filenames, or a different hash cannot establish authenticity. Without a trusted issuer response or validated signature, this certificate remains UNVERIFIED.")
                    .font(.footnote).foregroundStyle(AppColors.secondaryText)
            }
        }
        .navigationTitle("Verification")
        .scrollContentBackground(.hidden)
        .appScreenBackground()
    }
}

struct CertificateReviewView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let certificate: Certificate
    @State private var reason = ""
    @State private var errorMessage: String?

    var body: some View {
        Form {
            Section("Manual review") {
                Text("Teacher decisions are recorded in the audit history. Approval for participation does not convert an unverified document into an authenticated one.")
                TextField("Required decision reason", text: $reason, axis: .vertical)
                if let errorMessage {
                    Text(errorMessage).font(.footnote).foregroundStyle(AppColors.error)
                }
            }
            Section {
                Button("Approve for participation") {
                    let text = reason.trimmingCharacters(in: .whitespacesAndNewlines)
                    saveDecision(status: .unverified, action: "Teacher approved", reason: text, statusReason: "Teacher approved for participation; authenticity remains UNVERIFIED because no trusted source is available.")
                }
                Button("Reject submission", role: .destructive) {
                    let text = reason.trimmingCharacters(in: .whitespacesAndNewlines)
                    saveDecision(status: .suspicious, action: "Teacher rejected", reason: text, statusReason: text)
                }
            }
        }
        .navigationTitle("Teacher review")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func saveDecision(status: CertificateVerificationStatus, action: String, reason: String, statusReason: String) {
        guard !reason.isEmpty else {
            errorMessage = "Enter a decision reason."
            return
        }
        certificate.status = status
        certificate.teacherDecisionReason = "\(action): \(reason)"
        certificate.statusReason = statusReason
        modelContext.insert(CertificateAuditEntry(certificateID: certificate.id, action: action, reason: reason))
        do {
            try modelContext.save()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
