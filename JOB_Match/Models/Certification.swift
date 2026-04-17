// Certification.swift
// An engineer's calibration or competency certification with validity dates.

import Foundation
import SwiftData

@Model
final class Certification {
    var id: UUID
    var type: CertificationType
    var scope: String
    var issuedDate: Date
    var expiryDate: Date
    var issuingBody: String
    var certificateNumber: String

    var engineer: Engineer?

    init(
        id: UUID = UUID(),
        type: CertificationType,
        scope: String,
        issuedDate: Date,
        expiryDate: Date,
        issuingBody: String,
        certificateNumber: String
    ) {
        self.id = id
        self.type = type
        self.scope = scope
        self.issuedDate = issuedDate
        self.expiryDate = expiryDate
        self.issuingBody = issuingBody
        self.certificateNumber = certificateNumber
    }
}
