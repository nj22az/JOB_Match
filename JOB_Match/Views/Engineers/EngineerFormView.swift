// EngineerFormView.swift
// Add/edit form for an engineer's basic info.

import SwiftUI
import SwiftData

struct EngineerFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let engineer: Engineer?

    @State private var name = ""
    @State private var employeeNumber = ""
    @State private var homeBase = ""

    init(engineer: Engineer? = nil) {
        self.engineer = engineer
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                TextField("Employee Number", text: $employeeNumber)
                TextField("Home Base", text: $homeBase)
            }
            .navigationTitle(engineer == nil ? "New Engineer" : "Edit Engineer")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(name.isEmpty)
                }
            }
            .onAppear(perform: loadExisting)
        }
    }

    private func loadExisting() {
        guard let engineer else { return }
        name = engineer.name
        employeeNumber = engineer.employeeNumber
        homeBase = engineer.homeBase
    }

    private func save() {
        if let engineer {
            engineer.name = name
            engineer.employeeNumber = employeeNumber
            engineer.homeBase = homeBase
        } else {
            let eng = Engineer(name: name, employeeNumber: employeeNumber, homeBase: homeBase)
            modelContext.insert(eng)
        }
        dismiss()
    }
}
