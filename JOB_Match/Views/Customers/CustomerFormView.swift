// CustomerFormView.swift
// Add/edit form for a customer.

import SwiftUI
import SwiftData

struct CustomerFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let customer: Customer?

    @State private var name = ""
    @State private var siteAddress = ""
    @State private var primaryContact = ""
    @State private var phone = ""

    init(customer: Customer? = nil) {
        self.customer = customer
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Company Name", text: $name)
                TextField("Site Address", text: $siteAddress)
                TextField("Primary Contact", text: $primaryContact)
                TextField("Phone", text: $phone)
                    .keyboardType(.phonePad)
            }
            .navigationTitle(customer == nil ? "New Customer" : "Edit Customer")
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
        guard let customer else { return }
        name = customer.name
        siteAddress = customer.siteAddress
        primaryContact = customer.primaryContact
        phone = customer.phone
    }

    private func save() {
        if let customer {
            customer.name = name
            customer.siteAddress = siteAddress
            customer.primaryContact = primaryContact
            customer.phone = phone
        } else {
            let c = Customer(
                name: name,
                siteAddress: siteAddress,
                primaryContact: primaryContact,
                phone: phone
            )
            modelContext.insert(c)
        }
        dismiss()
    }
}
