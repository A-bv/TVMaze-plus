//
//  DetailSection.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import SwiftUI

struct DetailSection<Content: View>: View {
    private enum Constants {
        static var spacing: CGFloat { 14 }
    }

    let title: String
    var subtitle: String?
    var spokenTitle: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            header
                .accessibilityElement(children: .combine)
                .accessibilityLabel(spokenTitle ?? title)
                .accessibilityAddTraits(.isHeader)
            content
        }
        .accessibilityElement(children: .contain)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            Text(title)
                .font(.title2.weight(.bold))
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondaryText)
            }
        }
    }
}
