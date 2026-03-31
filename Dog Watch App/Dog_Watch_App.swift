import SwiftUI
import SwiftData
import FirebaseCore

@main
struct DogWatchApp: App {

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [
            Customer.self,
            Dog.self,
            DWInventoryItem.self,
            Job.self,
            JobMaterial.self
        ])
    }
}
