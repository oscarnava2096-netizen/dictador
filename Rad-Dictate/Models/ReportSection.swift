import Foundation

enum ReportSection: String, CaseIterable, Identifiable {
    case technique = "Technique"
    case findings = "Findings"
    case impression = "Impression"

    var id: String { self.rawValue }

    var placeholder: String {
        switch self {
        case .technique:
            return "Describe the imaging technique used..."
        case .findings:
            return "Document the radiological findings..."
        case .impression:
            return "Summarize the diagnostic impression..."
        }
    }
}
