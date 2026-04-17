// Loadcell.swift
// A force transducer installed in a testing machine.

import Foundation
import SwiftData

@Model
final class Loadcell {
    var id: UUID
    /// Full-scale capacity in newtons.
    var capacity: Double
    var serialNumber: String
    /// "static" or "dynamic".
    var type: String

    var equipment: CustomerEquipment?

    init(
        id: UUID = UUID(),
        capacity: Double,
        serialNumber: String,
        type: String = "static"
    ) {
        self.id = id
        self.capacity = capacity
        self.serialNumber = serialNumber
        self.type = type
    }
}
