import Foundation

enum ReportSection: String, CaseIterable, Identifiable {
    case technique = "Technique"
    case findings = "Findings"
    case impression = "Impression"

    var id: String { self.rawValue }
}
