// Job.swift
// A calibration job to be performed on customer equipment, with metrological requirements.

import Foundation
import SwiftData

@Model
final class Job {
    var id: UUID
    var jobType: JobType
    var standard: CalibrationStandard
    /// Required accuracy as % of reading (e.g. 0.5 for Class 0.5).
    var requiredAccuracyPercent: Double
    /// Machine family code needed for service kit matching (e.g. "5900").
    var requiredServiceKitFamily: String
    var requiredCertifications: [CertificationType]
    var scheduledDate: Date
    var status: JobStatus
    var notes: String

    var customer: Customer?
    var equipment: CustomerEquipment?
    var targetLoadcell: Loadcell?
    var targetExtensometer: Extensometer?

    @Relationship(deleteRule: .cascade, inverse: \TestPoint.job)
    var testPoints: [TestPoint] = []

    init(
        id: UUID = UUID(),
        jobType: JobType = .calibration,
        standard: CalibrationStandard,
        requiredAccuracyPercent: Double,
        requiredServiceKitFamily: String,
        requiredCertifications: [CertificationType] = [],
        scheduledDate: Date,
        status: JobStatus = .scheduled,
        notes: String = ""
    ) {
        self.id = id
        self.jobType = jobType
        self.standard = standard
        self.requiredAccuracyPercent = requiredAccuracyPercent
        self.requiredServiceKitFamily = requiredServiceKitFamily
        self.requiredCertifications = requiredCertifications
        self.scheduledDate = scheduledDate
        self.status = status
        self.notes = notes
    }

    /// Short display label combining customer and equipment info.
    var displayLabel: String {
        let customerName = customer?.name ?? "Unknown"
        let machineModel = equipment?.machineModel ?? "Unknown"
        return "\(customerName) — \(machineModel)"
    }
}
