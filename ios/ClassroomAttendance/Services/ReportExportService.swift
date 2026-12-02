import UIKit

enum ReportExportError: Error, LocalizedError {
    case invalidDateRange
    case exportDirectoryUnavailable

    var errorDescription: String? {
        switch self {
        case .invalidDateRange:
            return "Choose a valid report date range before exporting."
        case .exportDirectoryUnavailable:
            return "The report could not be prepared for sharing."
        }
    }
}

enum ReportExportService {
    @MainActor
    static func export(
        summary: ReportSummary,
        range: ReportDateRange,
        students: [StudentAttendancePerformance],
        generatedAt: Date
    ) throws -> URL {
        guard range.isValid() else { throw ReportExportError.invalidDateRange }
        let data = makePDF(
            summary: summary,
            range: range,
            students: students,
            generatedAt: generatedAt
        )
        guard let cachesDirectory = FileManager.default.urls(
            for: .cachesDirectory,
            in: .userDomainMask
        ).first else {
            throw ReportExportError.exportDirectoryUnavailable
        }

        let directory = cachesDirectory.appendingPathComponent("ReportExports", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent("attendance-report-\(UUID().uuidString).pdf")
        try data.write(to: url, options: .atomic)
        return url
    }

    @MainActor
    static func makePDF(
        summary: ReportSummary,
        range: ReportDateRange,
        students: [StudentAttendancePerformance],
        generatedAt: Date
    ) -> Data {
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        return renderer.pdfData { context in
            var y: CGFloat = 48
            let margin: CGFloat = 48
            let contentWidth = pageRect.width - margin * 2

            func drawText(
                _ text: String,
                x: CGFloat,
                y: CGFloat,
                width: CGFloat,
                font: UIFont,
                color: UIColor
            ) {
                let paragraph = NSMutableParagraphStyle()
                paragraph.lineBreakMode = .byTruncatingTail
                let attributes: [NSAttributedString.Key: Any] = [
                    .font: font,
                    .foregroundColor: color,
                    .paragraphStyle: paragraph
                ]
                (text as NSString).draw(
                    in: CGRect(x: x, y: y, width: width, height: font.lineHeight + 4),
                    withAttributes: attributes
                )
            }

            func drawTableHeader(continued: Bool = false) {
                drawText(
                    continued ? "Student performance (continued)" : "Student performance",
                    x: margin,
                    y: y,
                    width: contentWidth,
                    font: .boldSystemFont(ofSize: 14),
                    color: .darkText
                )
                y += 24
                let headings: [(String, CGFloat, CGFloat)] = [
                    ("Student", margin, 122),
                    ("Roll ID", margin + 126, 84),
                    ("Present", margin + 212, 58),
                    ("Absent", margin + 272, 58),
                    ("Late", margin + 332, 48),
                    ("Rate", margin + 386, 58)
                ]
                for (title, x, width) in headings {
                    drawText(title, x: x, y: y, width: width, font: .boldSystemFont(ofSize: 9), color: .darkGray)
                }
                y += 19
            }

            context.beginPage()
            drawText(
                "Classroom Student Attendance & Participation Log",
                x: margin,
                y: y,
                width: contentWidth,
                font: .boldSystemFont(ofSize: 18),
                color: .darkText
            )
            y += 28
            drawText(
                "Attendance report · \(range.label)",
                x: margin,
                y: y,
                width: contentWidth,
                font: .systemFont(ofSize: 11),
                color: .darkGray
            )
            y += 17
            drawText(
                "Generated \(generatedAt.formatted(date: .complete, time: .shortened))",
                x: margin,
                y: y,
                width: contentWidth,
                font: .systemFont(ofSize: 10),
                color: .gray
            )
            y += 30

            let metrics = [
                "Enrolled students: \(summary.totalEnrolledStudents)",
                "Attendance entries: \(summary.attendanceEntries)",
                "Present: \(summary.presentRecords)",
                "Absent: \(summary.absentRecords)",
                "Late: \(summary.lateRecords)",
                "Attendance rate: \(summary.attendancePercentage)%"
            ]
            for metric in metrics {
                drawText(
                    metric,
                    x: margin,
                    y: y,
                    width: contentWidth,
                    font: .systemFont(ofSize: 11),
                    color: .darkText
                )
                y += 17
            }
            y += 14
            drawTableHeader()

            for student in students {
                if y > pageRect.height - 60 {
                    context.beginPage()
                    y = 48
                    drawTableHeader(continued: true)
                }
                let row: [(String, CGFloat, CGFloat)] = [
                    (student.studentName, margin, 122),
                    (student.rollID, margin + 126, 84),
                    ("\(student.presentDays)", margin + 212, 58),
                    ("\(student.absentDays)", margin + 272, 58),
                    ("\(student.lateDays)", margin + 332, 48),
                    ("\(student.attendancePercentage)%", margin + 386, 58)
                ]
                for (value, x, width) in row {
                    drawText(value, x: x, y: y, width: width, font: .systemFont(ofSize: 9), color: .darkText)
                }
                y += 17
            }
        }
    }
}
