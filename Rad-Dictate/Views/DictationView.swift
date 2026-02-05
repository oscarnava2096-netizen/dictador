import SwiftUI

struct DictationView: View {
    @StateObject private var viewModel: DictationViewModel
    @State private var isAuthorized = false

    private enum Layout {
        static let sectionMinHeight: CGFloat = 100
        static let findingsMinHeight: CGFloat = 200
        static let buttonCornerRadius: CGFloat = 10
    }

    init(report: Report? = nil) {
        _viewModel = StateObject(wrappedValue: DictationViewModel(
            viewContext: PersistenceController.shared.container.viewContext,
            report: report
        ))
    }

    var body: some View {
        NavigationView {
            VStack {
                Text("Rad-Dictate")
                    .font(.largeTitle)
                    .padding()

                Picker("Section", selection: $viewModel.selectedSection) {
                    ForEach(ReportSection.allCases) { section in
                        Text(section.rawValue).tag(section)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)

                Form {
                    Section(header: Text("Technique")) {
                        TextEditor(text: Binding(
                            get: { viewModel.report.technique ?? "" },
                            set: { viewModel.report.technique = $0 }
                        ))
                        .frame(minHeight: Layout.sectionMinHeight)
                        .disabled(viewModel.isRecording && viewModel.selectedSection != .technique)
                    }
                    Section(header: Text("Findings")) {
                        TextEditor(text: Binding(
                            get: { viewModel.report.findings ?? "" },
                            set: { viewModel.report.findings = $0 }
                        ))
                        .frame(minHeight: Layout.findingsMinHeight)
                        .disabled(viewModel.isRecording && viewModel.selectedSection != .findings)
                    }
                    Section(header: Text("Impression")) {
                        TextEditor(text: Binding(
                            get: { viewModel.report.impression ?? "" },
                            set: { viewModel.report.impression = $0 }
                        ))
                        .frame(minHeight: Layout.sectionMinHeight)
                        .disabled(viewModel.isRecording && viewModel.selectedSection != .impression)
                    }
                }

                HStack {
                    Button(action: {
                        viewModel.toggleRecording()
                    }) {
                        Text(viewModel.isRecording ? "Stop" : "Record")
                            .font(.title)
                            .padding()
                            .background(viewModel.isRecording ? Color.red : Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(Layout.buttonCornerRadius)
                    }
                    .padding()
                    .disabled(!isAuthorized)

                    Button(action: {
                        viewModel.saveReport()
                    }) {
                        Text("Save")
                            .font(.title)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(Layout.buttonCornerRadius)
                    }
                    .padding()
                    .disabled(viewModel.isRecording)
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarLeading) {
                    Button("Copy", action: viewModel.copyToClipboard)
                }
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button("New", action: viewModel.newReport)
                    NavigationLink("History", destination: ReportHistoryView())
                }
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "An unknown error occurred.")
            }
            .alert("Saved", isPresented: $viewModel.showSaveConfirmation) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Report saved successfully.")
            }
            .onAppear {
                viewModel.requestAuthorization { authorized in
                    self.isAuthorized = authorized
                }
            }
        }
    }
}

struct DictationView_Previews: PreviewProvider {
    static var previews: some View {
        DictationView()
    }
}
