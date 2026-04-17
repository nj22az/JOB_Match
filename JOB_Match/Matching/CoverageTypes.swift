// CoverageTypes.swift
// Result types returned by CoverageAnalyzer. Pure value types with no SwiftData dependency.

import Foundation

/// Overall match status for an engineer against a job.
enum CoverageStatus: Sendable {
    case fullMatch
    case partialMatch
    case noMatch

    var label: String {
        switch self {
        case .fullMatch: "FULL MATCH"
        case .partialMatch: "PARTIAL MATCH"
        case .noMatch: "NO MATCH"
        }
    }
}

/// Why a test point is or isn't covered.
enum CoverageReason: Sendable {
    case covered
    case belowValidRange
    case aboveValidRange
    case calibrationExpired
    case insufficientTUR
    case noCandidate
}

/// Classification of a gap for machine-readable filtering.
enum GapKind: Sendable {
    case testPointUncovered
    case certificationMissing
    case certificationExpired
    case serviceKitMissing
}

/// Status of a single certification requirement check.
enum CertCheckStatus: Sendable {
    case valid
    case expiringSoon
    case expired
    case missing
}

// MARK: - Result aggregates

/// Complete coverage analysis result for one engineer–job pair.
struct CoverageResult {
    let overallStatus: CoverageStatus
    let pointResults: [TestPointCoverage]
    let certificationStatus: CertificationCoverage
    let serviceKitStatus: ServiceKitCoverage
    let gaps: [Gap]

    var gapCount: Int { gaps.count }
}

/// Coverage analysis for a single test point.
struct TestPointCoverage {
    let testPoint: TestPoint
    let coveredBy: ReferenceEquipment?
    let reason: CoverageReason
    /// Actual TUR achieved (requiredAccuracy / equipmentUncertainty). Nil if uncovered.
    let tur: Double?
}

/// Result of checking a single certification type requirement.
struct CertCheckResult {
    let type: CertificationType
    let status: CertCheckStatus
    let certification: Certification?
    /// True if the cert is valid but expires within 30 days of the job date.
    let expiryWarning: Bool
}

/// Aggregate certification coverage for a job.
struct CertificationCoverage {
    let required: [CertificationType]
    let results: [CertCheckResult]

    var allMet: Bool {
        results.allSatisfy { $0.status == .valid || $0.status == .expiringSoon }
    }
}

/// Service kit coverage for a job.
struct ServiceKitCoverage {
    let requiredFamily: String
    let matchedKit: ServiceKit?

    var isMet: Bool { matchedKit != nil }
}

/// A specific deficiency preventing full coverage, with actionable resolution advice.
struct Gap {
    let kind: GapKind
    /// Engineer-facing description of the gap.
    let detail: String
    /// Suggested action to close the gap.
    let suggestedResolution: String
}
