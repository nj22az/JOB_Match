// CustomerEquipmentFormView.swift
// Add form for customer equipment (testing machine + loadcells).

import SwiftUI
import SwiftData

struct CustomerEquipmentFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let customer: Customer

    @State private var machineModel = ""
    @State private var machineFamily = ""
    @State private var frameCapacityKN: Double = 50
    @State private var serialNumber = ""
    @State private var loadcellCapacityKN: Double = 10
    @State private var loadcellSerial = ""
    @State private var loadcellType = "static"

    var body: some View {
        NavigationStack {
            Form {
                Section("Machine") {
                    TextField("Model (e.g. Instron 5969)", text: $machineModel)
                    TextField("Family (e.g. 5900)", text: $machineFamily)
                    HStack {
                        Text("Frame Capacity (kN)")
                        Spacer()
                        TextField("50", value: $frameCapacityKN, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    TextField("Serial Number", text: $serialNumber)
                }

                Section("Loadcell") {
                    HStack {
                        Text("Capacity (kN)")
                        Spacer()
                        TextField("10", value: $loadcellCapacityKN, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    TextField("Serial Number", text: $loadcellSerial)
                    Picker("Type", selection: $loadcellType) {
                        Text("Static").tag("static")
                        Text("Dynamic").tag("dynamic")
                    }
                }
            }
            .navigationTitle("Add Equipment")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(machineModel.isEmpty || serialNumber.isEmpty)
                }
            }
        }
    }

    private func save() {
        let eq = CustomerEquipment(
            machineModel: machineModel,
            machineFamily: machineFamily,
            frameCapacity: frameCapacityKN * 1000,
            serialNumber: serialNumber
        )
        eq.customer = customer
        modelContext.insert(eq)

        if !loadcellSerial.isEmpty {
            let lc = Loadcell(
                capacity: loadcellCapacityKN * 1000,
                serialNumber: loadcellSerial,
                type: loadcellType
            )
            lc.equipment = eq
            modelContext.insert(lc)
        }

        dismiss()
    }
}
