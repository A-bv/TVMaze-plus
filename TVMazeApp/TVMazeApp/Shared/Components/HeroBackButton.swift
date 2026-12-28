//
//  HeroBackButton.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 28.12.2026.
//

import SwiftUI

/// The system's back button turns pale over a light picture, where its white arrow can't be seen.
struct HeroBackButton: View {
    private enum Constants {
        static let title = String(localized: "Back")
        static let icon = "chevron.backward"
        static let size: CGFloat = 44
    }

    let color: Color

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: Constants.icon)
                .font(.title3.weight(.medium))
                .foregroundStyle(color)
                .frame(width: Constants.size, height: Constants.size)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .glassEffect(.clear.interactive(), in: .circle)
        .accessibilityLabel(Constants.title)
    }
}
