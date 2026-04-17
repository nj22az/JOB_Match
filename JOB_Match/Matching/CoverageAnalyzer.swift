// CoverageAnalyzer.swift
// Pure matching algorithm: determines whether an engineer can perform a calibration job.
// No SwiftData imports — operates on model objects passed as arguments.

import Foundation

/// Analyses an engineer's capabilities against a job's metrological requirements.
struct CoverageAnalyzer {

    /// Default Test Uncertainty Ratio target (ISO 17025 convention: ≥ 4:1).
    static let defaultTURTarget: Double = 4.0

    /// Perform a full coverage analysis for the given engineer and job.
    ///
    /// - Parameters:
    ///   - engineer: The engineer whose certifications, equipment and kits are evaluated.
    ///   - job: The calibration job defining test points, required accuracy, certs and kit family.
    ///   - sharedServiceKits: Additional service kits accessible to any engineer (shared pool).
    ///   - turTarget: Minimum acceptable TUR (default 4.0).
    /// - Returns: A ``CoverageResult`` detailing point-by-point coverage, cert status, kit status and gaps.
    static func analyze(
        engineer: Engineer,
        job: Job,
        sharedServiceKits: [ServiceKit] = [],
        turTarget: Double = defaultTURTarget
    ) -> CoverageResult {

        let maxAllowedUncertainty = job.requiredAccuracyPercent / turTarget

        // --- Test point coverage ---
        let sortedPoints = job.testPoints.sorted { $0.absoluteForce < $1.absoluteForce }
        let pointResults = sortedPoints.map { tp in
            analyzeTestPoint(
                tp,
                equipment: engineer.referenceEquipment,
                maxAllowedUncertainty: maxAllowedUncertainty,
                requiredAccuracy: job.requiredAccuracyPercent,
                jobDate: job.scheduledDate
            )
        }

        // --- Certification coverage ---
        let certCoverage = analyzeCertifications(
            required: job.requiredCertifications,
            available: engineer.certifications,
            jobDate: job.scheduledDate
        )

        // --- Service kit coverage ---
        let allKits = engineer.serviceKits + sharedServiceKits
        let kitCoverage = analyzeServiceKit(
            requiredFamily: job.requiredServiceKitFamily,
            availableKits: allKits
        )

        // --- Collect gaps ---
        var gaps: [Gap] = []

        for pr in pointResults where pr.reason != .covered {
            gaps.append(gapForTestPoint(pr, maxAllowedUncertainty: maxAllowedUncertainty))
        }

        for cr in certCoverage.results {
            switch cr.status {
            case .missing:
                gaps.append(Gap(
                    kind: .certificationMissing,
                    detail: "\(cr.type.displayName) certification not on file.",
                    suggestedResolution: "Obtain \(cr.type.displayName) certification before the scheduled date."
                ))
            case .expired:
                let expiry = cr.certification.map { formatDate($0.expiryDate) } ?? "unknown"
                gaps.append(Gap(
                    kind: .certificationExpired,
                    detail: "\(cr.type.displayName) certification expired \(expiry).",
                    suggestedResolution: "Renew \(cr.type.displayName) certification."
                ))
            case .valid, .expiringSoon:
                break
            }
        }

        if !kitCoverage.isMet {
            gaps.append(Gap(
                kind: .serviceKitMissing,
                detail: "No service kit for machine family \"\(job.requiredServiceKitFamily)\".",
                suggestedResolution: "Obtain or borrow a calibration kit compatible with \(job.requiredServiceKitFamily)-series machines."
            ))
        }

        // --- Overall status ---
        let coveredCount = pointResults.filter { $0.reason == .covered }.count
        let overallStatus: CoverageStatus
        if certCoverage.allMet, kitCoverage.isMet, coveredCount == sortedPoints.count {
            overallStatus = .fullMatch
        } else if !certCoverage.allMet || coveredCount == 0 {
            overallStatus = .noMatch
        } else {
            overallStatus = .partialMatch
        }

        return CoverageResult(
            overallStatus: overallStatus,
            pointResults: pointResults,
            certificationStatus: certCoverage,
            serviceKitStatus: kitCoverage,
            gaps: gaps
        )
    }

    // MARK: - Test point analysis

    private static func analyzeTestPoint(
        _ tp: TestPoint,
        equipment: [ReferenceEquipment],
        maxAllowedUncertainty: Double,
        requiredAccuracy: Double,
        jobDate: Date
    ) -> TestPointCoverage {

        // Only force-type reference equipment is eligible.
        let forceRefs = equipment.filter { $0.type.isForceReference }

        // Build candidate list: valid date, in range, sufficient uncertainty.
        let candidates = forceRefs.filter { ref in
            ref.calibrationValidFrom <= jobDate
            && jobDate <= ref.calibrationValidTo
            && ref.calibratedLowerBound <= tp.absoluteForce
            && tp.absoluteForce <= ref.calibratedUpperBound
            && ref.uncertaintyPercentOfReading <= maxAllowedUncertainty
        }

        if let best = pickBest(from: candidates) {
            let actualTUR = requiredAccuracy / best.uncertaintyPercentOfReading
            return TestPointCoverage(
                testPoint: tp,
                coveredBy: best,
                reason: .covered,
                tur: actualTUR
            )
        }

        // No full candidate — find the most actionable near-miss reason.
        let (reason, nearMiss) = bestNearMissReason(
            for: tp,
            forceRefs: forceRefs,
            maxAllowedUncertainty: maxAllowedUncertainty,
            jobDate: jobDate
        )

        let tur: Double? = if let nm = nearMiss {
            requiredAccuracy / nm.uncertaintyPercentOfReading
        } else {
            nil
        }

        return TestPointCoverage(
            testPoint: tp,
            coveredBy: nil,
            reason: reason,
            tur: tur
        )
    }

    /// Select the best candidate: lowest uncertainty, tiebreak by smallest nominal capacity.
    private static func pickBest(from candidates: [ReferenceEquipment]) -> ReferenceEquipment? {
        candidates.min { a, b in
            if a.uncertaintyPercentOfReading != b.uncertaintyPercentOfReading {
                return a.uncertaintyPercentOfReading < b.uncertaintyPercentOfReading
            }
            return a.nominalCapacity < b.nominalCapacity
        }
    }

    /// Determine the most actionable reason a test point is not covered.
    /// Priority: calibrationExpired > insufficientTUR > belowValidRange > aboveValidRange > noCandidate.
    private static func bestNearMissReason(
        for tp: TestPoint,
        forceRefs: [ReferenceEquipment],
        maxAllowedUncertainty: Double,
        jobDate: Date
    ) -> (CoverageReason, ReferenceEquipment?) {

        // 1. Expired: covers range + TUR, but calibration not valid on job date.
        let expired = forceRefs.filter { ref in
            ref.calibratedLowerBound <= tp.absoluteForce
            && tp.absoluteForce <= ref.calibratedUpperBound
            && ref.uncertaintyPercentOfReading <= maxAllowedUncertainty
            && (ref.calibrationValidTo < jobDate || ref.calibrationValidFrom > jobDate)
        }
        if let best = pickBest(from: expired) {
            return (.calibrationExpired, best)
        }

        // 2. Insufficient TUR: covers range, calibration valid, but uncertainty too high.
        let turFail = forceRefs.filter { ref in
            ref.calibratedLowerBound <= tp.absoluteForce
            && tp.absoluteForce <= ref.calibratedUpperBound
            && ref.calibrationValidFrom <= jobDate
            && jobDate <= ref.calibrationValidTo
            && ref.uncertaintyPercentOfReading > maxAllowedUncertainty
        }
        if let best = turFail.min(by: { $0.uncertaintyPercentOfReading < $1.uncertaintyPercentOfReading }) {
            return (.insufficientTUR, best)
        }

        // 3. Range issues: valid calibration + good uncertainty, but point outside calibrated range.
        let rangeMiss = forceRefs.filter { ref in
            ref.uncertaintyPercentOfReading <= maxAllowedUncertainty
            && ref.calibrationValidFrom <= jobDate
            && jobDate <= ref.calibrationValidTo
        }
        if let closest = rangeMiss.min(by: {
            abs($0.calibratedLowerBound - tp.absoluteForce) < abs($1.calibratedLowerBound - tp.absoluteForce)
        }) {
            if tp.absoluteForce < closest.calibratedLowerBound {
                return (.belowValidRange, closest)
            } else {
                return (.aboveValidRange, closest)
            }
        }

        return (.noCandidate, nil)
    }

    // MARK: - Certification analysis

    private static func analyzeCertifications(
        required: [CertificationType],
        available: [Certification],
        jobDate: Date
    ) -> CertificationCoverage {

        let thirtyDays: TimeInterval = 30 * 24 * 3600
        let warningThreshold = jobDate.addingTimeInterval(thirtyDays)

        let results: [CertCheckResult] = required.map { reqType in
            let matching = available
                .filter { $0.type == reqType }
                .sorted { $0.expiryDate > $1.expiryDate }

            guard let best = matching.first else {
                return CertCheckResult(
                    type: reqType,
                    status: .missing,
                    certification: nil,
                    expiryWarning: false
                )
            }

            if best.expiryDate < jobDate {
                return CertCheckResult(
                    type: reqType,
                    status: .expired,
                    certification: best,
                    expiryWarning: false
                )
            }

            let warning = best.expiryDate <= warningThreshold
            return CertCheckResult(
                type: reqType,
                status: warning ? .expiringSoon : .valid,
                certification: best,
                expiryWarning: warning
            )
        }

        return CertificationCoverage(required: required, results: results)
    }

    // MARK: - Service kit analysis

    private static func analyzeServiceKit(
        requiredFamily: String,
        availableKits: [ServiceKit]
    ) -> ServiceKitCoverage {
        let matched = availableKits.first { kit in
            kit.compatibleMachineFamilies.contains(requiredFamily)
        }
        return ServiceKitCoverage(requiredFamily: requiredFamily, matchedKit: matched)
    }

    // MARK: - Gap description helpers

    private static func gapForTestPoint(
        _ pr: TestPointCoverage,
        maxAllowedUncertainty: Double
    ) -> Gap {
        let tp = pr.testPoint
        let forceStr = formatForce(tp.absoluteForce)

        let detail: String
        let resolution: String

        switch pr.reason {
        case .calibrationExpired:
            let name = pr.coveredBy.map { "\($0.manufacturer) \($0.model) (S/N \($0.serialNumber))" } ?? "reference"
            detail = "Test point \(forceStr) (\(tp.percentOfCapacity)%): \(name) covers the range but its calibration has expired."
            resolution = "Recalibrate the reference standard, or add a new reference valid at \(forceStr)."

        case .insufficientTUR:
            let unc = pr.coveredBy?.uncertaintyPercentOfReading ?? 0
            let turStr = String(format: "%.1f", (pr.tur ?? 0))
            detail = "Test point \(forceStr) (\(tp.percentOfCapacity)%): best available uncertainty is \(unc)% (TUR \(turStr):1, need 4:1)."
            resolution = "Add a reference valid at \(forceStr) with uncertainty ≤ \(String(format: "%.4f", maxAllowedUncertainty))%."

        case .belowValidRange:
            let name = pr.coveredBy.map { "\($0.manufacturer) \($0.model)" } ?? "reference"
            let lb = pr.coveredBy.map { formatForce($0.calibratedLowerBound) } ?? "?"
            detail = "Test point \(forceStr) (\(tp.percentOfCapacity)%): below valid range of \(name) (starts at \(lb))."
            resolution = "Add a proving cell ≤ \(forceStr) nominal, or deadweights covering \(forceStr)."

        case .aboveValidRange:
            let name = pr.coveredBy.map { "\($0.manufacturer) \($0.model)" } ?? "reference"
            let ub = pr.coveredBy.map { formatForce($0.calibratedUpperBound) } ?? "?"
            detail = "Test point \(forceStr) (\(tp.percentOfCapacity)%): above valid range of \(name) (ends at \(ub))."
            resolution = "Add a reference standard covering forces up to \(forceStr)."

        case .noCandidate:
            detail = "Test point \(forceStr) (\(tp.percentOfCapacity)%): no reference equipment available."
            resolution = "Add a proving cell or deadweight set valid at \(forceStr) with uncertainty ≤ \(String(format: "%.4f", maxAllowedUncertainty))%."

        case .covered:
            detail = ""
            resolution = ""
        }

        return Gap(kind: .testPointUncovered, detail: detail, suggestedResolution: resolution)
    }

    // MARK: - Formatting helpers

    private static func formatForce(_ newtons: Double) -> String {
        if newtons >= 1000 {
            let kn = newtons / 1000
            if kn.truncatingRemainder(dividingBy: 1) == 0 {
                return "\(Int(kn)) kN"
            }
            return String(format: "%.1f kN", kn)
        }
        if newtons.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(newtons)) N"
        }
        return String(format: "%.1f N", newtons)
    }

    private static func formatDate(_ date: Date) -> String {
        date.formatted(date: .abbreviated, time: .omitted)
    }
}
