//
//  KnownForSection.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import SwiftUI

struct KnownForSection: View {
    private enum Constants {
        static let title = String(localized: "Known for")
    }

    let credits: [ShowCreditItemModel]

    @Environment(\.tvMazeService) private var service

    var body: some View {
        DetailSection(title: Constants.title) {
            ShowCarousel(items: credits, show: \.show, caption: { Text($0.role.inSpokenLanguage) }) { credit in
                ShowDetailView(show: credit.show, service: service)
            }
        }
    }
}
