// ContentView.swift
// Root tab bar — Board (card matching) is the primary tab.

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Board", systemImage: "rectangle.portrait.on.rectangle.portrait.angled") {
                MatchView()
            }
            Tab("Jobs", systemImage: "list.clipboard") {
                JobsListView()
            }
            Tab("Engineers", systemImage: "person.2") {
                EngineersListView()
            }
            Tab("Customers", systemImage: "building.2") {
                CustomersListView()
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [
            Engineer.self, Certification.self, ReferenceEquipment.self,
            ServiceKit.self, Customer.self, CustomerEquipment.self,
            Loadcell.self, Extensometer.self, Job.self, TestPoint.self
        ], inMemory: true)
}
