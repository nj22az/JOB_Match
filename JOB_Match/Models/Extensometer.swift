// Extensometer.swift
// A strain-measurement device attached to a test specimen.

import Foundation
import SwiftData

@Model
final class Extensometer {
    var id: UUID
    var type: String
    /// Gauge length in millimetres.
    var gaugeLength: Double
    var serialNumber: String

    var equipment: CustomerEquipment?

    init(
        id: UUID = UUID(),
        type: String,
        gaugeLength: Double,
        serialNumber: String
    ) {
        self.id = id
        self.type = type
        self.gaugeLength = gaugeLength
        self.serialNumber = serialNumber
    }
}
