// StatusChip.swift
// Flat, thick-outlined status label (OK / PARTIAL / FAIL).

import SwiftUI

struct StatusChip: View {
    let status: CoverageStatus
    var compact: Bool = false

    var body: some View {
        Text(label)
            .font(.system(compact ? .caption2 : .caption, design: .monospaced, weight: .heavy))
            .foregroundStyle(color)
            .padding(.horizontal, compact ? 6 : 8)
            .padding(.vertical, compact ? 2 : 4)
            .background(
                RoundedRectangle(cornerRadius: Theme.chipRadius)
                    .fill(color.opacity(0.12))
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.chipRadius)
                    .strokeBorder(color, lineWidth: 2)
            )
    }

    private var label: String {
        switch status {
        case .fullMatch: "OK"
        case .partialMatch: "PARTIAL"
        case .noMatch: "FAIL"
        }
    }

    private var color: Color {
        Theme.statusColor(status)
    }
}
