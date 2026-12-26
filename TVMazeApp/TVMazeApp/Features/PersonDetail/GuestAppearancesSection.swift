//
//  GuestAppearancesSection.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import SwiftUI

struct GuestAppearancesSection: View {
    private enum Constants {
        static let title = String(localized: "Guest appearances")
        static let collapsedCount = 6
        static let spacing: CGFloat = 16
        static let textSpacing: CGFloat = 3
    }

    let appearances: [GuestAppearanceItemModel]

    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn
    @State private var isExpanded = false

    var body: some View {
        DetailSection(title: Constants.title) {
            VStack(alignment: .leading, spacing: Constants.spacing) {
                ForEach(visibleAppearances) { appearance in
                    VStack(alignment: .leading, spacing: Constants.textSpacing) {
                        Text(appearance.episode.name)
                            .font(.subheadline.weight(.semibold))
                        Text(appearance.details)
                            .font(.caption)
                            .foregroundStyle(.secondaryText)
                        Text(String(localized: "as \(appearance.character)"))
                            .font(.caption)
                            .foregroundStyle(.tint)
                    }
                    .spokenTitle(appearance.episode.spokenTitle, showName: appearance.showName, details: appearance.spokenDetails(in:))
                }
            }

            if isCollapsible {
                ShowAllButton(count: appearances.count, isExpanded: $isExpanded)
            }
        }
    }

    /// VoiceOver goes through the whole list, with no button to look for.
    private var isCollapsible: Bool {
        !isVoiceOverOn && appearances.count > Constants.collapsedCount
    }

    private var visibleAppearances: [GuestAppearanceItemModel] {
        isCollapsible && !isExpanded ? Array(appearances.prefix(Constants.collapsedCount)) : appearances
    }
}
