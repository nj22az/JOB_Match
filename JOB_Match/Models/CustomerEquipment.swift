// CustomerEquipment.swift
// A materials testing machine installed at a customer site.

import Foundation
import SwiftData

@Model
final class CustomerEquipment {
    var id: UUID
    var machineModel: String
    var machineFamily: String
    var frameCapacity: Double
    var serialNumber: String
    var installDate: Date?

    var customer: Customer?

    @Relationship(deleteRule: .cascade, inverse: \Loadcell.equipment)
    var loadcells: [Loadcell] = []

    @Relationship(deleteRule: .cascade, inverse: \Extensometer.equipment)
    var extensometers: [Extensometer] = []

    init(
        id: UUID = UUID(),
        machineModel: String,
        machineFamily: String,
        frameCapacity: Double,
        serialNumber: String,
        installDate: Date? = nil
    ) {
        self.id = id
        self.machineModel = machineModel
        self.machineFamily = machineFamily
        self.frameCapacity = frameCapacity
        self.serialNumber = serialNumber
        self.installDate = installDate
    }
}
