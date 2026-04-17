// ServiceKit.swift
// A consumables/adapters kit for servicing a specific machine family.

import Foundation
import SwiftData

@Model
final class ServiceKit {
    var id: UUID
    var name: String
    var compatibleMachineFamilies: [String]
    var contents: [String]
    var location: String

    var owner: Engineer?

    init(
        id: UUID = UUID(),
        name: String,
        compatibleMachineFamilies: [String],
        contents: [String],
        location: String
    ) {
        self.id = id
        self.name = name
        self.compatibleMachineFamilies = compatibleMachineFamilies
        self.contents = contents
        self.location = location
    }
}
