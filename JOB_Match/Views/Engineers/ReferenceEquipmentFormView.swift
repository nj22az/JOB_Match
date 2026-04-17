// ReferenceEquipmentFormView.swift
// Add form for a reference standard.

import SwiftUI
import SwiftData

struct ReferenceEquipmentFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let engineer: Engineer

    @State private var type: ReferenceType = .provingCell
    @State private var manufacturer = ""
    @State private var model = ""
    @State private var serialNumber = ""
    @State private var nominalCapacityKN: Double = 10
    @State private var lowerBoundN: Double = 200
    @State private var upperBoundN: Double = 10000
    @State private var uncertainty: Double = 0.03
    @State private var validFrom = Date()
    @State private var validTo = Calendar.current.date(byAdding: .year, value: 2, to: Date())!
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Equipment") {
                    Picker("Type", selection: $type) {
                        ForEach(ReferenceType.allCases) { rt in
                            Text(rt.displayName).tag(rt)
                        }
                    }
                    TextField("Manufacturer", text: $manufacturer)
                    TextField("Model", text: $model)
                    TextField("Serial Number", text: $serialNumber)
                }

                Section("Range (newtons)") {
                    HStack {
                        Text("Nominal Capacity (kN)")
                        Spacer()
                        TextField("10", value: $nominalCapacityKN, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    HStack {
                        Text("Lower Bound (N)")
                        Spacer()
                        TextField("200", value: $lowerBoundN, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                    HStack {
                        Text("Upper Bound (N)")
                        Spacer()
                        TextField("10000", value: $upperBoundN, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                    HStack {
                        Text("Uncertainty (% of reading)")
                        Spacer()
                        TextField("0.03", value: $uncertainty, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                }

                Section("Calibration Validity") {
                    DatePicker("Valid From", selection: $validFrom, displayedComponents: .date)
                    DatePicker("Valid To", selection: $validTo, displayedComponents: .date)
                }

                Section("Notes") {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Add Reference Equipment")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(serialNumber.isEmpty)
                }
            }
        }
    }

    private func save() {
        let ref = ReferenceEquipment(
            type: type,
            manufacturer: manufacturer,
            model: model,
            serialNumber: serialNumber,
            nominalCapacity: nominalCapacityKN * 1000,
            calibratedLowerBound: lowerBoundN,
            calibratedUpperBound: upperBoundN,
            uncertaintyPercentOfReading: uncertainty,
            calibrationValidFrom: validFrom,
            calibrationValidTo: validTo,
            notes: notes
        )
        ref.engineer = engineer
        modelContext.insert(ref)
        dismiss()
    }
}
