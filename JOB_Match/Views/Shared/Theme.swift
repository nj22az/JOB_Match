// Theme.swift
// Centralised design tokens for the flat, thick-line visual language.

import SwiftUI

enum Theme {
    static let cardRadius: CGFloat = 14
    static let chipRadius: CGFloat = 6
    static let stroke: CGFloat = 2.5
    static let heavyStroke: CGFloat = 3
    static let statusBarHeight: CGFloat = 8
    static let iconWeight: Font.Weight = .bold

    static func statusColor(_ status: CoverageStatus?) -> Color {
        switch status {
        case .fullMatch: .green
        case .partialMatch: .orange
        case .noMatch: .red
        case nil: Color(.separator)
        }
    }
}

extension View {
    /// Flat card: solid fill, thick stroked border, no shadow.
    func flatCard(borderColor: Color, lineWidth: CGFloat = Theme.stroke, radius: CGFloat = Theme.cardRadius) -> some View {
        self
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: radius))
            .overlay(
                RoundedRectangle(cornerRadius: radius)
                    .strokeBorder(borderColor, lineWidth: lineWidth)
            )
    }

    /// Bold, monochrome SF Symbol treatment used across the app.
    func flatIcon(_ weight: Font.Weight = Theme.iconWeight) -> some View {
        self
            .symbolRenderingMode(.monochrome)
            .fontWeight(weight)
    }
}
