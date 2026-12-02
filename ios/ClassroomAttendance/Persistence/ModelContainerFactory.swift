import SwiftData

enum ModelContainerFactory {
    @MainActor
    static func make() throws -> ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: false)
        return try ModelContainer(
            for: Student.self,
            AttendanceRecord.self,
            StudentNote.self,
            Certificate.self,
            CertificateAuditEntry.self,
            configurations: configuration
        )
    }
}
