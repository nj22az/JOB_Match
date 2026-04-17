// TestPoint.swift
// A single force test point within a calibration job.

import Foundation
import SwiftData

@Model
final class TestPoint {
    var id: UUID
    /// Percentage of loadcell capacity (e.g. 1.0, 2.0, 50.0, 100.0).
    var percentOfCapacity: Double
    /// Absolute force in newtons, derived from percentOfCapacity and loadcell capacity.
    var absoluteForce: Double
    var direction: Direction

    var job: Job?

    init(
        id: UUID = UUID(),
        percentOfCapacity: Double,
        absoluteForce: Double,
        direction: Direction
    ) {
        self.id = id
        self.percentOfCapacity = percentOfCapacity
        self.absoluteForce = absoluteForce
        self.direction = direction
    }

    /// Creates the conventional set of test points for a calibration standard and loadcell capacity.
    static func defaultSet(
        for standard: CalibrationStandard,
        capacity: Double
    ) -> [TestPoint] {
        standard.defaultTestPointPercents.map { percent in
            TestPoint(
                percentOfCapacity: percent,
                absoluteForce: percent / 100.0 * capacity,
                direction: .both
            )
        }
    }
}
