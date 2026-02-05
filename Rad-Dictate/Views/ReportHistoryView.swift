import SwiftUI
import CoreData

struct ReportHistoryView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Report.createdAt, ascending: false)],
        animation: .default)
    private var reports: FetchedResults<Report>

    @State private var errorMessage: String?
    @State private var showError: Bool = false

    var body: some View {
        Group {
            if reports.isEmpty {
                VStack(spacing: 12) {
                    Text("No Reports")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    Text("Saved reports will appear here.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(reports) { report in
                        NavigationLink(destination: DictationView(report: report)) {
                            VStack(alignment: .leading, spacing: 4) {
                                if let createdAt = report.createdAt {
                                    Text("Report from \(createdAt, formatter: itemFormatter)")
                                        .font(.body)
                                } else {
                                    Text("Report (unknown date)")
                                        .font(.body)
                                }
                                Text(report.findings ?? "No findings")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                            }
                        }
                    }
                    .onDelete(perform: deleteItems)
                }
            }
        }
        .navigationTitle("Report History")
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "An unknown error occurred.")
        }
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            offsets.map { reports[$0] }.forEach(viewContext.delete)

            do {
                try viewContext.save()
            } catch {
                errorMessage = "Failed to delete report: \(error.localizedDescription)"
                showError = true
            }
        }
    }
}

private let itemFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .medium
    formatter.timeStyle = .short
    return formatter
}()
