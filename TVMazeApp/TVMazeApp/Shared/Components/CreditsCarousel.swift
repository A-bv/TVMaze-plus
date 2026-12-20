//
//  CreditsCarousel.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import SwiftUI

struct CreditsCarousel<Destination: View>: View {
    private enum Constants {
        static var spacing: CGFloat { 14 }
        static var shadowSpace: CGFloat { 10 }
    }

    let title: String
    let credits: [CreditItemModel]
    @ViewBuilder let destination: (PersonItemModel) -> Destination

    var body: some View {
        DetailSection(title: title) {
            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: Constants.spacing) {
                    ForEach(credits) { credit in
                        NavigationLink {
                            destination(credit.person)
                        } label: {
                            PersonMedallion(credit: credit)
                        }
                        .buttonStyle(.plain)
                        .accessibilityInputLabels([credit.person.name])
                    }
                }
                .padding(.vertical, Constants.shadowSpace)
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
        }
    }
}
