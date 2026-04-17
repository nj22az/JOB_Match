// ReferenceEquipment.swift
// A calibrated reference standard (proving cell, deadweight set, etc.) with traceability data.

import Foundation
import SwiftData

@Model
final class ReferenceEquipment {
    var id: UUID
    var type: ReferenceType
    var manufacturer: String
    var model: String
    var serialNumber: String
    var assetTag: String?

    /// Nominal full-scale capacity in newtons.
    var nominalCapacity: Double

    /// Lower bound of the calibrated valid range in newtons (absolute).
    var calibratedLowerBound: Double

    /// Upper bound of the calibrated valid range in newtons (absolute).
    var calibratedUpperBound: Double

    /// Measurement uncertainty expressed as % of reading (e.g. 0.03 for ±0.03%).
    var uncertaintyPercentOfReading: Double

    var calibrationValidFrom: Date
    var calibrationValidTo: Date
    var lastVerifiedAt: Date?
    var notes: String

    var engineer: Engineer?

    init(
        id: UUID = UUID(),
        type: ReferenceType,
        manufacturer: String,
        model: String,
        serialNumber: String,
        assetTag: String? = nil,
        nominalCapacity: Double,
        calibratedLowerBound: Double,
        calibratedUpperBound: Double,
        uncertaintyPercentOfReading: Double,
        calibrationValidFrom: Date,
        calibrationValidTo: Date,
        lastVerifiedAt: Date? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.type = type
        self.manufacturer = manufacturer
        self.model = model
        self.serialNumber = serialNumber
        self.assetTag = assetTag
        self.nominalCapacity = nominalCapacity
        self.calibratedLowerBound = calibratedLowerBound
        self.calibratedUpperBound = calibratedUpperBound
        self.uncertaintyPercentOfReading = uncertaintyPercentOfReading
        self.calibrationValidFrom = calibrationValidFrom
        self.calibrationValidTo = calibrationValidTo
        self.lastVerifiedAt = lastVerifiedAt
        self.notes = notes
    }
}
