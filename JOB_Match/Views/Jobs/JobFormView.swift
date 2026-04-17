// JobFormView.swift
// Add/edit form for a calibration job.

import SwiftUI
import SwiftData

struct JobFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \Customer.name) private var customers: [Customer]

    let job: Job?

    @State private var jobType: JobType = .calibration
    @State private var standard: CalibrationStandard = .iso7500_1_class05
    @State private var accuracy: Double = 0.5
    @State private var scheduledDate = Date()
    @State private var status: JobStatus = .scheduled
    @State private var notes: String = ""
    @State private var selectedCustomer: Customer?
    @State private var selectedEquipment: CustomerEquipment?
    @State private var selectedLoadcell: Loadcell?

    init(job: Job? = nil) {
        self.job = job
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Job Type") {
                    Picker("Type", selection: $jobType) {
                        ForEach(JobType.allCases) { jt in
                            Text(jt.displayName).tag(jt)
                        }
                    }
                    Picker("Standard", selection: $standard) {
                        ForEach(CalibrationStandard.allCases) { s in
                            Text(s.displayName).tag(s)
                        }
                    }
                    HStack {
                        Text("Accuracy (%)")
                        Spacer()
                        TextField("0.5", value: $accuracy, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    Picker("Status", selection: $status) {
                        ForEach(JobStatus.allCases) { s in
                            Text(s.displayName).tag(s)
                        }
                    }
                    DatePicker("Scheduled", selection: $scheduledDate, displayedComponents: .date)
                }

                Section("Customer & Equipment") {
                    Picker("Customer", selection: $selectedCustomer) {
                        Text("None").tag(nil as Customer?)
                        ForEach(customers) { c in
                            Text(c.name).tag(c as Customer?)
                        }
                    }
                    if let customer = selectedCustomer {
                        Picker("Equipment", selection: $selectedEquipment) {
                            Text("None").tag(nil as CustomerEquipment?)
                            ForEach(customer.equipment) { eq in
                                Text(eq.machineModel).tag(eq as CustomerEquipment?)
                            }
                        }
                    }
                    if let equipment = selectedEquipment {
                        Picker("Loadcell", selection: $selectedLoadcell) {
                            Text("None").tag(nil as Loadcell?)
                            ForEach(equipment.loadcells) { lc in
                                Text("\(lc.serialNumber) — \(formatForce(lc.capacity))").tag(lc as Loadcell?)
                            }
                        }
                    }
                }

                Section("Notes") {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle(job == nil ? "New Job" : "Edit Job")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
            .onAppear(perform: loadExisting)
            .onChange(of: standard) { _, newStd in
                accuracy = newStd.defaultAccuracyPercent
            }
        }
    }

    private func loadExisting() {
        guard let job else { return }
        jobType = job.jobType
        standard = job.standard
        accuracy = job.requiredAccuracyPercent
        scheduledDate = job.scheduledDate
        status = job.status
        notes = job.notes
        selectedCustomer = job.customer
        selectedEquipment = job.equipment
        selectedLoadcell = job.targetLoadcell
    }

    private func save() {
        let target: Job
        if let existing = job {
            target = existing
        } else {
            target = Job(
                standard: standard,
                requiredAccuracyPercent: accuracy,
                requiredServiceKitFamily: selectedEquipment?.machineFamily ?? "",
                scheduledDate: scheduledDate
            )
            modelContext.insert(target)
        }

        target.jobType = jobType
        target.standard = standard
        target.requiredAccuracyPercent = accuracy
        target.requiredCertifications = standard.requiredCertifications
        target.requiredServiceKitFamily = selectedEquipment?.machineFamily ?? ""
        target.scheduledDate = scheduledDate
        target.status = status
        target.notes = notes
        target.customer = selectedCustomer
        target.equipment = selectedEquipment
        target.targetLoadcell = selectedLoadcell

        // Regenerate test points if creating new or standard changed.
        if job == nil || job?.standard != standard {
            // Remove old test points.
            for tp in target.testPoints {
                modelContext.delete(tp)
            }
            let capacity = selectedLoadcell?.capacity ?? selectedEquipment?.frameCapacity ?? 10_000
            let newPoints = TestPoint.defaultSet(for: standard, capacity: capacity)
            for tp in newPoints {
                tp.job = target
                modelContext.insert(tp)
            }
        }

        dismiss()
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
