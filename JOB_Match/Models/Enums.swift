// Enums.swift
// Domain enumerations for calibration job matching.

import Foundation

/// Types of calibration/competency certifications an engineer can hold.
enum CertificationType: String, Codable, CaseIterable, Identifiable {
    case iso7500_1
    case iso9513
    case astmE4
    case astmE83
    case internalCompetency
    case electricalSafety
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .iso7500_1: "ISO 7500-1"
        case .iso9513: "ISO 9513"
        case .astmE4: "ASTM E4"
        case .astmE83: "ASTM E83"
        case .internalCompetency: "Internal Competency"
        case .electricalSafety: "Electrical Safety"
        case .other: "Other"
        }
    }
}

/// Types of reference measurement equipment.
enum ReferenceType: String, Codable, CaseIterable, Identifiable {
    case provingCell
    case deadweightSet
    case extensometerRef
    case multimeter
    case pressureRef
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .provingCell: "Proving Cell"
        case .deadweightSet: "Deadweight Set"
        case .extensometerRef: "Extensometer Reference"
        case .multimeter: "Multimeter"
        case .pressureRef: "Pressure Reference"
        case .other: "Other"
        }
    }

    /// Whether this equipment type is used for force measurement.
    var isForceReference: Bool {
        switch self {
        case .provingCell, .deadweightSet: true
        default: false
        }
    }
}

/// The kind of work to be performed.
enum JobType: String, Codable, CaseIterable, Identifiable {
    case calibration
    case verification
    case preventiveMaintenance
    case repair

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .calibration: "Calibration"
        case .verification: "Verification"
        case .preventiveMaintenance: "Preventive Maintenance"
        case .repair: "Repair"
        }
    }
}

/// Calibration standard and accuracy class that defines test requirements.
enum CalibrationStandard: String, Codable, CaseIterable, Identifiable {
    case iso7500_1_class05
    case iso7500_1_class1
    case astmE4
    case iso9513_class05
    case custom

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .iso7500_1_class05: "ISO 7500-1 Class 0.5"
        case .iso7500_1_class1: "ISO 7500-1 Class 1"
        case .astmE4: "ASTM E4"
        case .iso9513_class05: "ISO 9513 Class 0.5"
        case .custom: "Custom"
        }
    }

    /// Default required accuracy (% of reading) for this standard.
    var defaultAccuracyPercent: Double {
        switch self {
        case .iso7500_1_class05: 0.5
        case .iso7500_1_class1: 1.0
        case .astmE4: 1.0
        case .iso9513_class05: 0.5
        case .custom: 1.0
        }
    }

    /// Default test point percentages for this standard.
    var defaultTestPointPercents: [Double] {
        switch self {
        case .iso7500_1_class05:
            [1, 2, 5, 10, 20, 50, 100]
        case .iso7500_1_class1:
            [2, 5, 10, 20, 50, 100]
        case .astmE4:
            [10, 20, 40, 60, 80, 100]
        case .iso9513_class05:
            [1, 2, 5, 10, 20, 50, 100]
        case .custom:
            [10, 20, 50, 100]
        }
    }

    /// Required certification types for performing calibration to this standard.
    var requiredCertifications: [CertificationType] {
        switch self {
        case .iso7500_1_class05, .iso7500_1_class1:
            [.iso7500_1]
        case .astmE4:
            [.astmE4]
        case .iso9513_class05:
            [.iso9513]
        case .custom:
            [.internalCompetency]
        }
    }
}

/// Current status of a job.
enum JobStatus: String, Codable, CaseIterable, Identifiable {
    case draft
    case scheduled
    case inProgress
    case complete

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .draft: "Draft"
        case .scheduled: "Scheduled"
        case .inProgress: "In Progress"
        case .complete: "Complete"
        }
    }
}

/// Force direction for a test point.
enum Direction: String, Codable, CaseIterable, Identifiable {
    case tension
    case compression
    case both

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .tension: "Tension"
        case .compression: "Compression"
        case .both: "Both"
        }
    }
}
