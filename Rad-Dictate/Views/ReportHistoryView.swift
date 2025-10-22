import SwiftUI
import CoreData

struct ReportHistoryView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Report.createdAt, ascending: false)],
        animation: .default)
    private var reports: FetchedResults<Report>

    var body: some View {
        List {
            ForEach(reports) { report in
                NavigationLink(destination: DictationView(report: report)) {
                    VStack(alignment: .leading) {
                        if let createdAt = report.createdAt {
                            Text("Report from \(createdAt, formatter: itemFormatter)")
                        } else {
                            Text("Report from an unknown date")
                        }
                        Text(report.findings ?? "No findings")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .onDelete(perform: deleteItems)
        }
        .navigationTitle("Report History")
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            offsets.map { reports[$0] }.forEach(viewContext.delete)

            do {
                try viewContext.save()
            } catch {
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }
}

private let itemFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    formatter.timeStyle = .medium
    return formatter
}()
