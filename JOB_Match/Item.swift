//
//  Item.swift
//  JOB_Match
//
//  Created by Nils Johansson on 2026-04-17.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
