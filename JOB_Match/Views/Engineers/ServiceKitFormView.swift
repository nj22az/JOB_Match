// ServiceKitFormView.swift
// Add form for a service kit.

import SwiftUI
import SwiftData

struct ServiceKitFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let engineer: Engineer

    @State private var name = ""
    @State private var families = ""
    @State private var contents = ""
    @State private var location = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Kit Name", text: $name)
                TextField("Machine Families (comma-separated)", text: $families)
                TextField("Contents (comma-separated)", text: $contents, axis: .vertical)
                    .lineLimit(3...6)
                TextField("Location", text: $location)
            }
            .navigationTitle("Add Service Kit")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(name.isEmpty)
                }
            }
        }
    }

    private func save() {
        let familyList = families.split(separator: ",").map { String($0.trimmingCharacters(in: .whitespaces)) }
        let contentList = contents.split(separator: ",").map { String($0.trimmingCharacters(in: .whitespaces)) }

        let kit = ServiceKit(
            name: name,
            compatibleMachineFamilies: familyList,
            contents: contentList,
            location: location
        )
        kit.owner = engineer
        modelContext.insert(kit)
        dismiss()
    }
}
