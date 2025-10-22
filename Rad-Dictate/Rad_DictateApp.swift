import SwiftUI

@main
struct Rad_DictateApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            DictationView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
