// JobDetailView.swift
// Detail view for a single calibration job showing requirements and test points.

import SwiftUI
import SwiftData

struct JobDetailView: View {
    @Bindable var job: Job
    @State private var showingEdit = false

    var body: some View {
        List {
            Section("Job Info") {
                LabeledContent("Type", value: job.jobType.displayName)
                LabeledContent("Standard", value: job.standard.displayName)
                LabeledContent("Accuracy", value: "\(String(format: "%.1f", job.requiredAccuracyPercent))% of reading")
                LabeledContent("Status", value: job.status.displayName)
                LabeledContent("Date", value: job.scheduledDate.formatted(date: .long, time: .omitted))
            }

            if let customer = job.customer {
                Section("Customer") {
                    LabeledContent("Name", value: customer.name)
                    LabeledContent("Site", value: customer.siteAddress)
                }
            }

            if let equipment = job.equipment {
                Section("Equipment") {
                    LabeledContent("Machine", value: equipment.machineModel)
                    LabeledContent("Family", value: equipment.machineFamily)
                    LabeledContent("Serial", value: equipment.serialNumber)
                }
            }

            if let loadcell = job.targetLoadcell {
                Section("Target Loadcell") {
                    LabeledContent("Capacity", value: ForceFormat.string(loadcell.capacity))
                    LabeledContent("Serial", value: loadcell.serialNumber)
                    LabeledContent("Type", value: loadcell.type)
                }
            }

            Section("Required Certifications") {
                ForEach(job.requiredCertifications, id: \.self) { cert in
                    Text(cert.displayName)
                }
            }

            Section("Test Points") {
                let sorted = job.testPoints.sorted { $0.absoluteForce < $1.absoluteForce }
                ForEach(sorted) { tp in
                    HStack {
                        Text(PercentFormat.string(tp.percentOfCapacity))
                            .font(.system(.body, design: .monospaced, weight: .semibold))
                            .frame(width: 60, alignment: .trailing)
                        Text(ForceFormat.string(tp.absoluteForce))
                            .font(.system(.body, design: .monospaced))
                            .frame(width: 80, alignment: .trailing)
                        Spacer()
                        Text(tp.direction.displayName)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            if !job.notes.isEmpty {
                Section("Notes") {
                    Text(job.notes)
                }
            }
        }
        .navigationTitle("Job Detail")
        .toolbar {
            Button("Edit") { showingEdit = true }
        }
        .sheet(isPresented: $showingEdit) {
            JobFormView(job: job)
        }
    }
}
