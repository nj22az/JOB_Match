// CertificationFormView.swift
// Add form for an engineer certification.

import SwiftUI
import SwiftData

struct CertificationFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let engineer: Engineer

    @State private var type: CertificationType = .iso7500_1
    @State private var scope = ""
    @State private var issuedDate = Date()
    @State private var expiryDate = Calendar.current.date(byAdding: .year, value: 2, to: Date())!
    @State private var issuingBody = ""
    @State private var certificateNumber = ""

    var body: some View {
        NavigationStack {
            Form {
                Picker("Type", selection: $type) {
                    ForEach(CertificationType.allCases) { ct in
                        Text(ct.displayName).tag(ct)
                    }
                }
                TextField("Scope", text: $scope)
                DatePicker("Issued", selection: $issuedDate, displayedComponents: .date)
                DatePicker("Expires", selection: $expiryDate, displayedComponents: .date)
                TextField("Issuing Body", text: $issuingBody)
                TextField("Certificate Number", text: $certificateNumber)
            }
            .navigationTitle("Add Certification")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
        }
    }

    private func save() {
        let cert = Certification(
            type: type,
            scope: scope,
            issuedDate: issuedDate,
            expiryDate: expiryDate,
            issuingBody: issuingBody,
            certificateNumber: certificateNumber
        )
        cert.engineer = engineer
        modelContext.insert(cert)
        dismiss()
    }
}
