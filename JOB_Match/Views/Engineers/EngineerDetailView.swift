// EngineerDetailView.swift
// Detail view with tabs for an engineer's certifications, reference equipment, and service kits.

import SwiftUI
import SwiftData

struct EngineerDetailView: View {
    @Bindable var engineer: Engineer
    @State private var showingEdit = false
    @State private var showingAddCert = false
    @State private var showingAddEquipment = false
    @State private var showingAddKit = false

    var body: some View {
        List {
            Section("Info") {
                LabeledContent("Employee #", value: engineer.employeeNumber)
                LabeledContent("Home Base", value: engineer.homeBase)
            }

            Section {
                ForEach(engineer.certifications) { cert in
                    certRow(cert)
                }
                .onDelete(perform: deleteCerts)
                Button("Add Certification") { showingAddCert = true }
            } header: {
                Text("Certifications (\(engineer.certifications.count))")
            }

            Section {
                ForEach(engineer.referenceEquipment) { ref in
                    equipmentRow(ref)
                }
                .onDelete(perform: deleteEquipment)
                Button("Add Reference Equipment") { showingAddEquipment = true }
            } header: {
                Text("Reference Equipment (\(engineer.referenceEquipment.count))")
            }

            Section {
                ForEach(engineer.serviceKits) { kit in
                    kitRow(kit)
                }
                .onDelete(perform: deleteKits)
                Button("Add Service Kit") { showingAddKit = true }
            } header: {
                Text("Service Kits (\(engineer.serviceKits.count))")
            }
        }
        .navigationTitle(engineer.name)
        .toolbar {
            Button("Edit") { showingEdit = true }
        }
        .sheet(isPresented: $showingEdit) {
            EngineerFormView(engineer: engineer)
        }
        .sheet(isPresented: $showingAddCert) {
            CertificationFormView(engineer: engineer)
        }
        .sheet(isPresented: $showingAddEquipment) {
            ReferenceEquipmentFormView(engineer: engineer)
        }
        .sheet(isPresented: $showingAddKit) {
            ServiceKitFormView(engineer: engineer)
        }
    }

    private func certRow(_ cert: Certification) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(cert.type.displayName)
                    .font(.body)
                Spacer()
                if cert.expiryDate < Date() {
                    Text("EXPIRED")
                        .font(.system(.caption2, design: .monospaced, weight: .bold))
                        .foregroundStyle(.red)
                }
            }
            HStack(spacing: 8) {
                Text(cert.issuingBody)
                Text("Expires \(cert.expiryDate.formatted(date: .abbreviated, time: .omitted))")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    private func equipmentRow(_ ref: ReferenceEquipment) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text("\(ref.manufacturer) \(ref.model)")
                Spacer()
                Text(ref.type.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 8) {
                Text("S/N \(ref.serialNumber)")
                Text("Range: \(formatForce(ref.calibratedLowerBound))–\(formatForce(ref.calibratedUpperBound))")
                Text("±\(String(format: "%.3f", ref.uncertaintyPercentOfReading))%")
            }
            .font(.system(.caption, design: .monospaced))
            .foregroundStyle(.secondary)
            HStack {
                Text("Cal: \(ref.calibrationValidFrom.formatted(date: .abbreviated, time: .omitted)) – \(ref.calibrationValidTo.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption2)
                    .foregroundStyle(ref.calibrationValidTo < Date() ? .red : .secondary)
            }
        }
    }

    private func kitRow(_ kit: ServiceKit) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(kit.name)
            Text("Families: \(kit.compatibleMachineFamilies.joined(separator: ", "))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func deleteCerts(offsets: IndexSet) {
        let sorted = engineer.certifications
        for index in offsets {
            engineer.certifications.removeAll { $0.id == sorted[index].id }
        }
    }

    private func deleteEquipment(offsets: IndexSet) {
        let sorted = engineer.referenceEquipment
        for index in offsets {
            engineer.referenceEquipment.removeAll { $0.id == sorted[index].id }
        }
    }

    private func deleteKits(offsets: IndexSet) {
        let sorted = engineer.serviceKits
        for index in offsets {
            engineer.serviceKits.removeAll { $0.id == sorted[index].id }
        }
    }

    private func formatForce(_ n: Double) -> String {
        if n >= 1000 {
            let kn = n / 1000
            if kn.truncatingRemainder(dividingBy: 1) == 0 { return "\(Int(kn)) kN" }
            return String(format: "%.1f kN", kn)
        }
        if n.truncatingRemainder(dividingBy: 1) == 0 { return "\(Int(n)) N" }
        return String(format: "%.1f N", n)
    }
}
