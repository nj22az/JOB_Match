// SeedData.swift
// First-launch seed data that exercises every coverage scenario.

import Foundation
import SwiftData

enum SeedData {

    /// Populates the store with sample data on first launch only.
    static func populateIfNeeded(context: ModelContext) {
        let descriptor = FetchDescriptor<Engineer>()
        let count = (try? context.fetchCount(descriptor)) ?? 0
        guard count == 0 else { return }
        populate(context: context)
    }

    /// Creates 2 engineers, reference equipment, certifications, customers, and 3 jobs.
    static func populate(context: ModelContext) {

        // MARK: - Dates

        let cal = Calendar.current
        func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
            cal.date(from: DateComponents(year: y, month: m, day: d))!
        }

        // MARK: - Engineer A — well-equipped

        let engA = Engineer(name: "Alice Lindström", employeeNumber: "ENG-101", homeBase: "Stockholm")
        context.insert(engA)

        let certA1 = Certification(
            type: .iso7500_1,
            scope: "Force calibration up to 600 kN",
            issuedDate: date(2025, 3, 1),
            expiryDate: date(2027, 3, 1),
            issuingBody: "SWEDAC",
            certificateNumber: "SE-FC-2025-0042"
        )
        certA1.engineer = engA
        context.insert(certA1)

        let certA2 = Certification(
            type: .iso9513,
            scope: "Extensometer calibration Class 0.5",
            issuedDate: date(2025, 6, 1),
            expiryDate: date(2027, 6, 1),
            issuingBody: "SWEDAC",
            certificateNumber: "SE-EX-2025-0018"
        )
        certA2.engineer = engA
        context.insert(certA2)

        // 600 kN proving cell — valid 30000–600000 N (5%–100%), 0.02% unc
        let pc600kN = ReferenceEquipment(
            type: .provingCell,
            manufacturer: "Morehouse",
            model: "600 kN Proving Ring",
            serialNumber: "MH-600K-2281",
            assetTag: "REF-005",
            nominalCapacity: 600_000,
            calibratedLowerBound: 30_000,
            calibratedUpperBound: 600_000,
            uncertaintyPercentOfReading: 0.02,
            calibrationValidFrom: date(2025, 2, 1),
            calibrationValidTo: date(2027, 2, 1),
            notes: "Covers upper range for 600 kN jobs. Pair with 100 kN cell for lower decades."
        )
        pc600kN.engineer = engA
        context.insert(pc600kN)

        // 100 kN proving cell — valid 2000–100000 N, 0.02% unc
        let pc100kN = ReferenceEquipment(
            type: .provingCell,
            manufacturer: "GTM",
            model: "Series K 100 kN",
            serialNumber: "GTM-100K-4417",
            assetTag: "REF-001",
            nominalCapacity: 100_000,
            calibratedLowerBound: 2_000,
            calibratedUpperBound: 100_000,
            uncertaintyPercentOfReading: 0.02,
            calibrationValidFrom: date(2025, 2, 1),
            calibrationValidTo: date(2027, 2, 1),
            notes: "Covers lower range for 600 kN jobs. Annual calibration by RISE."
        )
        pc100kN.engineer = engA
        context.insert(pc100kN)

        // 10 kN proving cell — valid 200–10000 N, 0.03% unc
        let pc10kN = ReferenceEquipment(
            type: .provingCell,
            manufacturer: "HBM",
            model: "U10M",
            serialNumber: "HBM-U10M-8821",
            assetTag: "REF-002",
            nominalCapacity: 10_000,
            calibratedLowerBound: 200,
            calibratedUpperBound: 10_000,
            uncertaintyPercentOfReading: 0.03,
            calibrationValidFrom: date(2025, 4, 1),
            calibrationValidTo: date(2027, 4, 1),
            notes: ""
        )
        pc10kN.engineer = engA
        context.insert(pc10kN)

        // 1 kN proving cell — valid 20–1000 N, 0.03% unc
        let pc1kN = ReferenceEquipment(
            type: .provingCell,
            manufacturer: "HBM",
            model: "U1A",
            serialNumber: "HBM-U1A-3309",
            assetTag: "REF-003",
            nominalCapacity: 1_000,
            calibratedLowerBound: 20,
            calibratedUpperBound: 1_000,
            uncertaintyPercentOfReading: 0.03,
            calibrationValidFrom: date(2025, 4, 1),
            calibrationValidTo: date(2027, 4, 1),
            notes: ""
        )
        pc1kN.engineer = engA
        context.insert(pc1kN)

        // Deadweight set — valid 5–200 N, 0.005% unc
        let dwSet = ReferenceEquipment(
            type: .deadweightSet,
            manufacturer: "Morehouse",
            model: "DWS-200N",
            serialNumber: "MH-DW-200-0056",
            assetTag: "REF-004",
            nominalCapacity: 200,
            calibratedLowerBound: 5,
            calibratedUpperBound: 200,
            uncertaintyPercentOfReading: 0.005,
            calibrationValidFrom: date(2025, 1, 15),
            calibrationValidTo: date(2027, 1, 15),
            notes: "20 masses, 5 N to 200 N"
        )
        dwSet.engineer = engA
        context.insert(dwSet)

        // Service kits for Engineer A
        let kitA1 = ServiceKit(
            name: "5900 Series Calibration Kit",
            compatibleMachineFamilies: ["5900", "5500"],
            contents: ["Load string adapters", "Alignment fixtures", "Communication cables", "Calibration software USB"],
            location: "Service van A"
        )
        kitA1.owner = engA
        context.insert(kitA1)

        let kitA2 = ServiceKit(
            name: "8800 / ElectroPuls Kit",
            compatibleMachineFamilies: ["8800", "ElectroPuls"],
            contents: [
                "Readout unit (Nobel/Tovey)",
                "3/4\" screw-on tension adapter (bottom)",
                "Hydraulic fittings",
                "Dynamic load cell adapters",
                "Compression platens",
                "Cooling hoses",
                "Communication cables"
            ],
            location: "Service van A"
        )
        kitA2.owner = engA
        context.insert(kitA2)

        // MARK: - Engineer B — has gaps

        let engB = Engineer(name: "Erik Nilsson", employeeNumber: "ENG-202", homeBase: "Gothenburg")
        context.insert(engB)

        // ISO 7500-1 cert — EXPIRED (ended 2026-03-15)
        let certB1 = Certification(
            type: .iso7500_1,
            scope: "Force calibration up to 100 kN",
            issuedDate: date(2024, 3, 15),
            expiryDate: date(2026, 3, 15),
            issuingBody: "SWEDAC",
            certificateNumber: "SE-FC-2024-0099"
        )
        certB1.engineer = engB
        context.insert(certB1)

        // Internal competency — valid but expiring soon (within 30 days of job dates)
        let certB2 = Certification(
            type: .internalCompetency,
            scope: "General calibration competency",
            issuedDate: date(2025, 7, 1),
            expiryDate: date(2026, 7, 10),
            issuingBody: "Instron Internal",
            certificateNumber: "IC-2025-0203"
        )
        certB2.engineer = engB
        context.insert(certB2)

        // 10 kN proving cell — valid but narrower range (500–10000 N)
        let pcB10kN = ReferenceEquipment(
            type: .provingCell,
            manufacturer: "HBM",
            model: "U10M",
            serialNumber: "HBM-U10M-7720",
            nominalCapacity: 10_000,
            calibratedLowerBound: 500,
            calibratedUpperBound: 10_000,
            uncertaintyPercentOfReading: 0.04,
            calibrationValidFrom: date(2025, 5, 1),
            calibrationValidTo: date(2027, 5, 1),
            notes: "Narrower calibrated range than usual"
        )
        pcB10kN.engineer = engB
        context.insert(pcB10kN)

        // No service kit for 5900 — only has an 8800 kit
        let kitB = ServiceKit(
            name: "8800 Service Kit",
            compatibleMachineFamilies: ["8800"],
            contents: ["Hydraulic adapters", "Seals"],
            location: "Service van B"
        )
        kitB.owner = engB
        context.insert(kitB)

        // MARK: - Customers

        let customerA = Customer(
            name: "Volvo Cars — Torslanda",
            siteAddress: "Torslandavägen 10, 405 31 Gothenburg",
            primaryContact: "Maria Svensson",
            phone: "+46 31 555 0100"
        )
        context.insert(customerA)

        let machineA = CustomerEquipment(
            machineModel: "Instron 5969",
            machineFamily: "5900",
            frameCapacity: 50_000,
            serialNumber: "5969-V-2019-00847",
            installDate: date(2019, 8, 15)
        )
        machineA.customer = customerA
        context.insert(machineA)

        let lcA = Loadcell(capacity: 10_000, serialNumber: "LC-2518-10K", type: "static")
        lcA.equipment = machineA
        context.insert(lcA)

        let customerB = Customer(
            name: "Sandvik Coromant — Gimo",
            siteAddress: "Industrigatan 1, 748 30 Gimo",
            primaryContact: "Anders Berg",
            phone: "+46 295 555 200"
        )
        context.insert(customerB)

        let machineB = CustomerEquipment(
            machineModel: "Instron 8802",
            machineFamily: "8800",
            frameCapacity: 600_000,
            serialNumber: "8802-S-2021-01234",
            installDate: date(2021, 3, 1)
        )
        machineB.customer = customerB
        context.insert(machineB)

        let lcB = Loadcell(capacity: 600_000, serialNumber: "LC-4401-600K", type: "dynamic")
        lcB.equipment = machineB
        context.insert(lcB)

        // MARK: - Jobs

        // Job 1: Fully matches Engineer A.
        // 10 kN loadcell, Class 0.5, Volvo site.
        let job1 = Job(
            standard: .iso7500_1_class05,
            requiredAccuracyPercent: 0.5,
            requiredServiceKitFamily: "5900",
            requiredCertifications: [.iso7500_1],
            scheduledDate: date(2026, 6, 15),
            notes: "Annual calibration"
        )
        job1.customer = customerA
        job1.equipment = machineA
        job1.targetLoadcell = lcA
        context.insert(job1)

        for tp in TestPoint.defaultSet(for: .iso7500_1_class05, capacity: 10_000) {
            tp.job = job1
            context.insert(tp)
        }

        // Job 2: Partially matches Engineer A (needs deadweights for lowest points).
        // Same machine, but custom low test points added.
        let job2 = Job(
            standard: .iso7500_1_class05,
            requiredAccuracyPercent: 0.5,
            requiredServiceKitFamily: "5900",
            requiredCertifications: [.iso7500_1],
            scheduledDate: date(2026, 7, 1),
            notes: "Extended low-force verification requested by customer"
        )
        job2.customer = customerA
        job2.equipment = machineA
        job2.targetLoadcell = lcA
        context.insert(job2)

        // Standard points plus two extra low ones below the 1 kN cell's range.
        let job2Points: [(Double, Double)] = [
            (0.01, 1), (0.05, 5),          // below deadweight set lower bound or barely inside
            (1, 100), (2, 200), (5, 500),
            (10, 1_000), (20, 2_000), (50, 5_000), (100, 10_000)
        ]
        for (pct, force) in job2Points {
            let tp = TestPoint(percentOfCapacity: pct, absoluteForce: force, direction: .both)
            tp.job = job2
            context.insert(tp)
        }

        // Job 3: Fails for Engineer B (expired cert + no 600 kN cells).
        // 600 kN loadcell, ISO 7500-1 Class 1, Sandvik site.
        // Needs 600 kN + 100 kN proving cells stacked, readout, and 3/4" tension adapter.
        let job3 = Job(
            standard: .iso7500_1_class1,
            requiredAccuracyPercent: 1.0,
            requiredServiceKitFamily: "8800",
            requiredCertifications: [.iso7500_1],
            scheduledDate: date(2026, 6, 20),
            notes: "Post-repair verification. Compression: 600K + 100K cells + readout. Tension: add 3/4\" bottom adapter."
        )
        job3.customer = customerB
        job3.equipment = machineB
        job3.targetLoadcell = lcB
        context.insert(job3)

        for tp in TestPoint.defaultSet(for: .iso7500_1_class1, capacity: 600_000) {
            tp.job = job3
            context.insert(tp)
        }

        try? context.save()
    }
}
