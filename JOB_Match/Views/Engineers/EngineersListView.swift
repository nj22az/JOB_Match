// EngineersListView.swift
// List of all engineers.

import SwiftUI
import SwiftData

struct EngineersListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Engineer.name) private var engineers: [Engineer]
    @State private var showingAddEngineer = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(engineers) { engineer in
                    NavigationLink(destination: EngineerDetailView(engineer: engineer)) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(engineer.name)
                            HStack(spacing: 12) {
                                Text(engineer.employeeNumber)
                                Text(engineer.homeBase)
                            }
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete(perform: deleteEngineers)
            }
            .navigationTitle("Engineers")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingAddEngineer = true } label: {
                        Label("Add", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddEngineer) {
                EngineerFormView()
            }
        }
    }

    private func deleteEngineers(offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(engineers[index])
        }
    }
}
