//
//  CrewSection.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import SwiftUI

struct CrewSection<Destination: View>: View {
    private enum Constants {
        static var title: String { String(localized: "Crew") }
        static var collapsedCount: Int { 8 }
    }

    let crew: [CreditItemModel]
    @ViewBuilder let destination: (PersonItemModel) -> Destination

    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn
    @State private var isExpanded = false

    var body: some View {
        DetailSection(title: Constants.title) {
            VStack(spacing: 0) {
                ForEach(visibleCrew) { credit in
                    NavigationLink {
                        destination(credit.person)
                    } label: {
                        CreditRow(name: credit.person.name, role: credit.role)
                    }
                    .buttonStyle(.plain)
                    .accessibilityInputLabels([credit.person.name])
                }
            }

            if isCollapsible {
                ShowAllButton(count: crew.count, isExpanded: $isExpanded)
            }
        }
    }

    /// VoiceOver goes through the whole list, with no button to look for.
    private var isCollapsible: Bool {
        !isVoiceOverOn && crew.count > Constants.collapsedCount
    }

    private var visibleCrew: [CreditItemModel] {
        isCollapsible && !isExpanded ? Array(crew.prefix(Constants.collapsedCount)) : crew
    }
}
