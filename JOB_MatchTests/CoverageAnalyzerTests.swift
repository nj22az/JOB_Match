// CoverageAnalyzerTests.swift
// Unit tests for the coverage matching algorithm — the core of the app.

import Foundation
import Testing
import SwiftData
@testable import JOB_Match

@Suite("CoverageAnalyzer")
@MainActor
struct CoverageAnalyzerTests {

    // MARK: - Helpers

    private func makeContainer() throws -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(
            for: Engineer.self, Certification.self, ReferenceEquipment.self,
                 ServiceKit.self, Customer.self, CustomerEquipment.self,
                 Loadcell.self, Extensometer.self, Job.self, TestPoint.self,
            configurations: config
        )
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day))!
    }

    /// Creates a standard engineer with an ISO 7500-1 cert valid until 2027.
    private func makeEngineer(context: ModelContext) -> Engineer {
        let engineer = Engineer(name: "Alice Smith", employeeNumber: "ENG-001", homeBase: "Stockholm")
        context.insert(engineer)

        let cert = Certification(
            type: .iso7500_1,
            scope: "Force calibration up to 100 kN",
            issuedDate: date(2025, 6, 1),
            expiryDate: date(2027, 6, 1),
            issuingBody: "SWEDAC",
            certificateNumber: "CERT-001"
        )
        cert.engineer = engineer
        context.insert(cert)

        let kit = ServiceKit(
            name: "5900 Cal Kit",
            compatibleMachineFamilies: ["5900"],
            contents: ["Cables", "Adapters"],
            location: "Van"
        )
        kit.owner = engineer
        context.insert(kit)

        return engineer
    }

    /// Creates a 10 kN loadcell Class 0.5 job scheduled for 2026-06-15.
    private func makeJob(
        context: ModelContext,
        capacity: Double = 10_000,
        standard: CalibrationStandard = .iso7500_1_class05,
        accuracy: Double = 0.5,
        certifications: [CertificationType] = [.iso7500_1],
        scheduledDate: Date? = nil
    ) -> Job {
        let job = Job(
            standard: standard,
            requiredAccuracyPercent: accuracy,
            requiredServiceKitFamily: "5900",
            requiredCertifications: certifications,
            scheduledDate: scheduledDate ?? date(2026, 6, 15)
        )
        context.insert(job)

        let testPoints = TestPoint.defaultSet(for: standard, capacity: capacity)
        for tp in testPoints {
            tp.job = job
            context.insert(tp)
        }
        return job
    }

    /// Creates a proving cell and assigns it to the engineer.
    private func addProvingCell(
        to engineer: Engineer,
        context: ModelContext,
        serialNumber: String,
        nominalCapacity: Double,
        lowerBound: Double,
        upperBound: Double,
        uncertainty: Double = 0.03,
        validFrom: Date? = nil,
        validTo: Date? = nil
    ) -> ReferenceEquipment {
        let ref = ReferenceEquipment(
            type: .provingCell,
            manufacturer: "HBM",
            model: "U\(Int(nominalCapacity / 1000))M",
            serialNumber: serialNumber,
            nominalCapacity: nominalCapacity,
            calibratedLowerBound: lowerBound,
            calibratedUpperBound: upperBound,
            uncertaintyPercentOfReading: uncertainty,
            calibrationValidFrom: validFrom ?? date(2025, 1, 1),
            calibrationValidTo: validTo ?? date(2027, 1, 1)
        )
        ref.engineer = engineer
        context.insert(ref)
        return ref
    }

    // MARK: - 1. Happy path

    @Test("Full match — 10 kN + 1 kN proving cells cover all points")
    func happyPath() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let engineer = makeEngineer(context: context)

        // 10 kN cell valid 200–10000 N
        _ = addProvingCell(to: engineer, context: context,
                           serialNumber: "PC-10K-001",
                           nominalCapacity: 10_000,
                           lowerBound: 200, upperBound: 10_000)

        // 1 kN cell valid 20–1000 N
        _ = addProvingCell(to: engineer, context: context,
                           serialNumber: "PC-1K-001",
                           nominalCapacity: 1_000,
                           lowerBound: 20, upperBound: 1_000)

        let job = makeJob(context: context)
        try context.save()

        let result = CoverageAnalyzer.analyze(engineer: engineer, job: job)

        #expect(result.overallStatus == .fullMatch)
        #expect(result.pointResults.allSatisfy { $0.reason == .covered })
        #expect(result.gaps.isEmpty)

        // 100 N (1% of 10 kN) should be covered by the 1 kN cell (only it covers below 200 N).
        let point100N = result.pointResults.first { $0.testPoint.absoluteForce == 100 }
        #expect(point100N?.coveredBy?.serialNumber == "PC-1K-001")

        // 10000 N should be covered by the 10 kN cell (only it covers above 1000 N).
        let point10kN = result.pointResults.first { $0.testPoint.absoluteForce == 10_000 }
        #expect(point10kN?.coveredBy?.serialNumber == "PC-10K-001")

        // All TURs should be >= 4.0.
        for pr in result.pointResults {
            #expect((pr.tur ?? 0) >= 4.0)
        }
    }

    // MARK: - 2. Gap at low end

    @Test("Partial match — only 10 kN cell, gap at 100 N and 200 N")
    func gapAtLowEnd() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let engineer = makeEngineer(context: context)

        // 10 kN cell with tighter lower bound: valid 500–10000 N (5%–100%).
        _ = addProvingCell(to: engineer, context: context,
                           serialNumber: "PC-10K-002",
                           nominalCapacity: 10_000,
                           lowerBound: 500, upperBound: 10_000)

        let job = makeJob(context: context)
        try context.save()

        let result = CoverageAnalyzer.analyze(engineer: engineer, job: job)

        #expect(result.overallStatus == .partialMatch)

        // 100 N and 200 N should be uncovered.
        let gapPoints = result.pointResults.filter { $0.reason != .covered }
        #expect(gapPoints.count == 2)

        let gapForces = Set(gapPoints.map { $0.testPoint.absoluteForce })
        #expect(gapForces.contains(100))
        #expect(gapForces.contains(200))

        // Both should be .belowValidRange.
        #expect(gapPoints.allSatisfy { $0.reason == .belowValidRange })

        // 500 N and above should be covered.
        let covered = result.pointResults.filter { $0.reason == .covered }
        #expect(covered.count == 5)
    }

    // MARK: - 3. Expired reference

    @Test("Gap — 1 kN cell exists but calibration expired")
    func expiredReference() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let engineer = makeEngineer(context: context)

        // 10 kN cell: valid, covers 500–10000 N.
        _ = addProvingCell(to: engineer, context: context,
                           serialNumber: "PC-10K-003",
                           nominalCapacity: 10_000,
                           lowerBound: 500, upperBound: 10_000)

        // 1 kN cell: EXPIRED calibration (ended 2026-03-15, job is 2026-06-15).
        _ = addProvingCell(to: engineer, context: context,
                           serialNumber: "PC-1K-003",
                           nominalCapacity: 1_000,
                           lowerBound: 20, upperBound: 1_000,
                           validFrom: date(2024, 3, 15),
                           validTo: date(2026, 3, 15))

        let job = makeJob(context: context)
        try context.save()

        let result = CoverageAnalyzer.analyze(engineer: engineer, job: job)

        #expect(result.overallStatus == .partialMatch)

        // 100 N and 200 N should have gaps.
        let point100 = result.pointResults.first { $0.testPoint.absoluteForce == 100 }
        #expect(point100?.reason == .calibrationExpired)

        let point200 = result.pointResults.first { $0.testPoint.absoluteForce == 200 }
        #expect(point200?.reason == .calibrationExpired)
    }

    // MARK: - 4. Insufficient TUR

    @Test("Gap — cell uncertainty too high, TUR only 2:1")
    func insufficientTUR() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let engineer = makeEngineer(context: context)

        // Cell with 0.05% uncertainty. Job needs 0.1% accuracy → TUR = 2:1 (need 4:1).
        _ = addProvingCell(to: engineer, context: context,
                           serialNumber: "PC-10K-TUR",
                           nominalCapacity: 10_000,
                           lowerBound: 100, upperBound: 10_000,
                           uncertainty: 0.05)

        let job = makeJob(context: context, accuracy: 0.1)
        try context.save()

        let result = CoverageAnalyzer.analyze(engineer: engineer, job: job)

        // All test points have insufficient TUR.
        #expect(result.pointResults.allSatisfy { $0.reason == .insufficientTUR })

        // TUR should be 2.0 for each.
        for pr in result.pointResults {
            #expect(pr.tur == 2.0)
        }

        // With no points covered and certs valid, this is noMatch.
        #expect(result.overallStatus == .noMatch)
    }

    // MARK: - 5. Certification missing

    @Test("No match — all equipment valid but ISO 7500-1 cert missing")
    func certMissing() throws {
        let container = try makeContainer()
        let context = container.mainContext

        // Engineer WITHOUT the standard cert — only has internal competency.
        let engineer = Engineer(name: "Bob Jones", employeeNumber: "ENG-002", homeBase: "Gothenburg")
        context.insert(engineer)

        let wrongCert = Certification(
            type: .internalCompetency,
            scope: "General",
            issuedDate: date(2025, 1, 1),
            expiryDate: date(2027, 1, 1),
            issuingBody: "Internal",
            certificateNumber: "IC-001"
        )
        wrongCert.engineer = engineer
        context.insert(wrongCert)

        let kit = ServiceKit(
            name: "5900 Kit",
            compatibleMachineFamilies: ["5900"],
            contents: ["Cables"],
            location: "Van"
        )
        kit.owner = engineer
        context.insert(kit)

        // Good equipment — covers everything.
        _ = addProvingCell(to: engineer, context: context,
                           serialNumber: "PC-10K-CERT",
                           nominalCapacity: 10_000,
                           lowerBound: 100, upperBound: 10_000)

        let job = makeJob(context: context)
        try context.save()

        let result = CoverageAnalyzer.analyze(engineer: engineer, job: job)

        // Cert missing → noMatch even though equipment covers all points.
        #expect(result.overallStatus == .noMatch)
        #expect(result.certificationStatus.allMet == false)

        let certGaps = result.gaps.filter { $0.kind == .certificationMissing }
        #expect(certGaps.count == 1)
        #expect(certGaps.first?.detail.contains("ISO 7500-1") == true)
    }

    // MARK: - 6. Deadweight rescue

    @Test("Deadweight set covers low test points that proving cells cannot reach")
    func deadweightRescue() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let engineer = makeEngineer(context: context)

        // 10 kN cell valid 500–10000 N (can't reach low points).
        _ = addProvingCell(to: engineer, context: context,
                           serialNumber: "PC-10K-DW",
                           nominalCapacity: 10_000,
                           lowerBound: 500, upperBound: 10_000)

        // Deadweight set valid 5–200 N to rescue the low end.
        let dw = ReferenceEquipment(
            type: .deadweightSet,
            manufacturer: "Morehouse",
            model: "DW-200",
            serialNumber: "DW-001",
            nominalCapacity: 200,
            calibratedLowerBound: 5,
            calibratedUpperBound: 200,
            uncertaintyPercentOfReading: 0.01,
            calibrationValidFrom: date(2025, 1, 1),
            calibrationValidTo: date(2027, 1, 1)
        )
        dw.engineer = engineer
        context.insert(dw)

        // Job with extra low test points: add 0.1% and 0.5% (10 N, 50 N) to the standard set.
        let job = Job(
            standard: .iso7500_1_class05,
            requiredAccuracyPercent: 0.5,
            requiredServiceKitFamily: "5900",
            requiredCertifications: [.iso7500_1],
            scheduledDate: date(2026, 6, 15)
        )
        context.insert(job)

        // Standard points plus two extra low points.
        let allPercents: [(Double, Double)] = [
            (0.1, 10), (0.5, 50),
            (1, 100), (2, 200), (5, 500),
            (10, 1_000), (20, 2_000), (50, 5_000), (100, 10_000)
        ]
        for (pct, force) in allPercents {
            let tp = TestPoint(percentOfCapacity: pct, absoluteForce: force, direction: .both)
            tp.job = job
            context.insert(tp)
        }

        try context.save()

        let result = CoverageAnalyzer.analyze(engineer: engineer, job: job)

        #expect(result.overallStatus == .fullMatch)
        #expect(result.pointResults.allSatisfy { $0.reason == .covered })

        // 10 N and 50 N should be covered by the deadweight set.
        let point10N = result.pointResults.first { $0.testPoint.absoluteForce == 10 }
        #expect(point10N?.coveredBy?.serialNumber == "DW-001")

        let point50N = result.pointResults.first { $0.testPoint.absoluteForce == 50 }
        #expect(point50N?.coveredBy?.serialNumber == "DW-001")

        // 100 N and 200 N also rescued by deadweights (within 5–200 N).
        let point100N = result.pointResults.first { $0.testPoint.absoluteForce == 100 }
        #expect(point100N?.coveredBy?.serialNumber == "DW-001")
    }
}
