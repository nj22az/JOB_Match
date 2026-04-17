// CustomerDetailView.swift
// Detail view for a customer showing contact info and installed equipment.

import SwiftUI
import SwiftData

struct CustomerDetailView: View {
    @Bindable var customer: Customer
    @State private var showingEdit = false
    @State private var showingAddEquipment = false

    var body: some View {
        List {
            Section("Contact") {
                LabeledContent("Contact", value: customer.primaryContact)
                LabeledContent("Phone", value: customer.phone)
                LabeledContent("Address", value: customer.siteAddress)
            }

            Section {
                ForEach(customer.equipment) { eq in
                    equipmentRow(eq)
                }
                .onDelete(perform: deleteEquipment)
                Button("Add Equipment") { showingAddEquipment = true }
            } header: {
                Text("Equipment (\(customer.equipment.count))")
            }
        }
        .navigationTitle(customer.name)
        .toolbar {
            Button("Edit") { showingEdit = true }
        }
        .sheet(isPresented: $showingEdit) {
            CustomerFormView(customer: customer)
        }
        .sheet(isPresented: $showingAddEquipment) {
            CustomerEquipmentFormView(customer: customer)
        }
    }

    private func equipmentRow(_ eq: CustomerEquipment) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(eq.machineModel)
                    .font(.body)
                Spacer()
                Text(eq.machineFamily)
                    .font(.caption)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(.quaternary, in: Capsule())
            }
            HStack(spacing: 8) {
                Text("S/N \(eq.serialNumber)")
                Text("Frame: \(formatForce(eq.frameCapacity))")
                Text("\(eq.loadcells.count) loadcell\(eq.loadcells.count == 1 ? "" : "s")")
            }
            .font(.system(.caption, design: .monospaced))
            .foregroundStyle(.secondary)
        }
    }

    private func deleteEquipment(offsets: IndexSet) {
        for index in offsets {
            customer.equipment.remove(at: index)
        }
    }

    private func formatForce(_ n: Double) -> String {
        if n >= 1000 {
            let kn = n / 1000
            if kn.truncatingRemainder(dividingBy: 1) == 0 { return "\(Int(kn)) kN" }
            return String(format: "%.1f kN", kn)
        }
        return "\(Int(n)) N"
    }
}
