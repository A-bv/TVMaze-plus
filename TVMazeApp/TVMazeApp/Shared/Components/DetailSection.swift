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
        .modifier(SpokenSection())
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

/// Only for VoiceOver: a container would hide what it holds from the arrow keys.
private struct SpokenSection: ViewModifier {
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn

    func body(content: Content) -> some View {
        if isVoiceOverOn {
            content.accessibilityElement(children: .contain)
        } else {
            content
        }
    }
}
