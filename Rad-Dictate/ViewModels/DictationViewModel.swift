import Foundation
import SwiftUI
import CoreData

class DictationViewModel: ObservableObject {
    @Published var report: Report
    @Published var isRecording: Bool = false
    @Published var selectedSection: ReportSection = .findings

    private let speechRecognizer = SpeechRecognizer()
    private var textSnapshot: [ReportSection: String] = [:]
    private var viewContext: NSManagedObjectContext

    init(viewContext: NSManagedObjectContext, report: Report? = nil) {
        self.viewContext = viewContext
        if let report = report {
            self.report = report
        } else {
            self.report = Report(context: viewContext)
            self.report.id = UUID()
            self.report.createdAt = Date()
        }

        self.speechRecognizer.transcriptHandler = { [weak self] transcript in
            guard let self = self else { return }

            let baseText = self.textSnapshot[self.selectedSection] ?? ""
            let fullText = baseText.isEmpty ? transcript : baseText + " " + transcript

            switch self.selectedSection {
            case .technique:
                self.report.technique = fullText
            case .findings:
                self.report.findings = fullText
            case .impression:
                self.report.impression = fullText
            }
        }
    }

    func startRecording() {
        textSnapshot[.technique] = report.technique ?? ""
        textSnapshot[.findings] = report.findings ?? ""
        textSnapshot[.impression] = report.impression ?? ""

        speechRecognizer.startTranscribing()
        isRecording = true
    }

    func stopRecording() {
        speechRecognizer.stopTranscribing()
        isRecording = false
        textSnapshot.removeAll()
    }

    func toggleRecording() {
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }

    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        speechRecognizer.requestAuthorization(completion: completion)
    }

    func saveReport() {
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
    }

    func copyToClipboard() {
        let technique = "Technique:\n\(report.technique ?? "")"
        let findings = "\n\nFindings:\n\(report.findings ?? "")"
        let impression = "\n\nImpression:\n\(report.impression ?? "")"

        let reportText = technique + findings + impression
        UIPasteboard.general.string = reportText
    }

    func newReport() {
        let newReport = Report(context: viewContext)
        newReport.id = UUID()
        newReport.createdAt = Date()
        self.report = newReport
    }
}
