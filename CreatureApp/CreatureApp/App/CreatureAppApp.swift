import SwiftUI
import SwiftData

@main
struct CreatureAppApp: App {
    @State private var storeManager = StoreManager()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(storeManager)
        }
        .modelContainer(PersistenceController.shared)
    }
}
