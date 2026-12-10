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

    @State private var isExpanded = false

    var body: some View {
        DetailSection(title: Constants.title) {
            VStack(spacing: 0) {
                ForEach(isExpanded ? crew : Array(crew.prefix(Constants.collapsedCount))) { credit in
                    NavigationLink {
                        destination(credit.person)
                    } label: {
                        CreditRow(name: credit.person.name, role: credit.role)
                    }
                    .buttonStyle(.plain)
                }
            }

            if crew.count > Constants.collapsedCount {
                ShowAllButton(count: crew.count, isExpanded: $isExpanded)
            }
        }
    }
}
