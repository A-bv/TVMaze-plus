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

    private let collapse = ListCollapse(limit: Constants.collapsedCount)

    var body: some View {
        DetailSection(title: Constants.title) {
            VStack(spacing: 0) {
                ForEach(collapse.visible(crew)) { credit in
                    NavigationLink {
                        destination(credit.person)
                    } label: {
                        CreditRow(name: credit.person.name, role: credit.role)
                    }
                    .buttonStyle(.plain)
                    .accessibilityInputLabels([credit.person.name])
                }
            }

            if collapse.applies(to: crew) {
                ShowAllButton(count: crew.count, isExpanded: collapse.$isExpanded)
            }
        }
    }
}
