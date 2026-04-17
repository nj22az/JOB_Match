// Customer.swift
// A customer site with contact info and installed equipment.

import Foundation
import SwiftData

@Model
final class Customer {
    var id: UUID
    var name: String
    var siteAddress: String
    var primaryContact: String
    var phone: String

    @Relationship(deleteRule: .cascade, inverse: \CustomerEquipment.customer)
    var equipment: [CustomerEquipment] = []

    init(
        id: UUID = UUID(),
        name: String,
        siteAddress: String,
        primaryContact: String,
        phone: String
    ) {
        self.id = id
        self.name = name
        self.siteAddress = siteAddress
        self.primaryContact = primaryContact
        self.phone = phone
    }
}
