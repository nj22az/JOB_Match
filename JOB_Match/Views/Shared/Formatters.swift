// Formatters.swift
// Shared value formatters. Single source of truth for force / percent display.

import Foundation

enum ForceFormat {
    /// Format newtons as "N" or "kN" with minimal decimals.
    static func string(_ newtons: Double) -> String {
        if newtons >= 1000 {
            let kn = newtons / 1000
            if kn.truncatingRemainder(dividingBy: 1) == 0 { return "\(Int(kn)) kN" }
            return String(format: "%.1f kN", kn)
        }
        if newtons.truncatingRemainder(dividingBy: 1) == 0 { return "\(Int(newtons)) N" }
        return String(format: "%.1f N", newtons)
    }
}

enum PercentFormat {
    static func string(_ pct: Double) -> String {
        if pct.truncatingRemainder(dividingBy: 1) == 0 { return "\(Int(pct))%" }
        return String(format: "%.2f%%", pct)
    }
}
