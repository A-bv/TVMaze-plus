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

    private let collapse = ListCollapse(limit: Constants.collapsedCount)

    var body: some View {
        DetailSection(title: Constants.title) {
            VStack(alignment: .leading, spacing: Constants.spacing) {
                ForEach(collapse.visible(appearances)) { appearance in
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

            if collapse.applies(to: appearances) {
                ShowAllButton(count: appearances.count, isExpanded: collapse.$isExpanded)
            }
        }
    }
}
