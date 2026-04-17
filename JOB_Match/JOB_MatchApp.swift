// JOB_MatchApp.swift
// App entry point — configures the SwiftData model container with all domain types.

import SwiftUI
import SwiftData

@main
struct JOB_MatchApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Engineer.self,
            Certification.self,
            ReferenceEquipment.self,
            ServiceKit.self,
            Customer.self,
            CustomerEquipment.self,
            Loadcell.self,
            Extensometer.self,
            Job.self,
            TestPoint.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            SeedData.populateIfNeeded(context: container.mainContext)
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
