// Engineer.swift
// A field service calibration engineer with certifications, reference equipment, and service kits.

import Foundation
import SwiftData

@Model
final class Engineer {
    var id: UUID
    var name: String
    var employeeNumber: String
    var homeBase: String

    @Relationship(deleteRule: .cascade, inverse: \Certification.engineer)
    var certifications: [Certification] = []

    @Relationship(deleteRule: .cascade, inverse: \ReferenceEquipment.engineer)
    var referenceEquipment: [ReferenceEquipment] = []

    @Relationship(deleteRule: .nullify, inverse: \ServiceKit.owner)
    var serviceKits: [ServiceKit] = []

    init(
        id: UUID = UUID(),
        name: String,
        employeeNumber: String,
        homeBase: String
    ) {
        self.id = id
        self.name = name
        self.employeeNumber = employeeNumber
        self.homeBase = homeBase
    }
}
