// StatusChip.swift
// A small colored label showing coverage status (green/amber/red).

import SwiftUI

struct StatusChip: View {
    let status: CoverageStatus

    var body: some View {
        Text(label)
            .font(.system(.caption2, design: .monospaced, weight: .semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(color, in: Capsule())
    }

    private var label: String {
        switch status {
        case .fullMatch: "OK"
        case .partialMatch: "PARTIAL"
        case .noMatch: "FAIL"
        }
    }

    private var color: Color {
        switch status {
        case .fullMatch: .green
        case .partialMatch: .orange
        case .noMatch: .red
        }
    }
}
