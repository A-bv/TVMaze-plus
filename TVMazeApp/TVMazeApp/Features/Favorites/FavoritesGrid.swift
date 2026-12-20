//
//  FavoritesGrid.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 11.11.2026.
//

import NeumorphicSwiftUI
import SwiftUI

struct FavoritesGrid: View {
    private enum Constants {
        static let spacing: CGFloat = 14
        static let columnCount = 3
        static let posterAspectRatio: CGFloat = 2 / 3
        static let posterCornerRadius: CGFloat = 14
        static let badgeOffset: CGFloat = -8
    }

    let favorites: [SavedShowModel]
    let viewModel: FavoritesViewModel
    let isEditing: Bool

    @Environment(\.tvMazeService) private var service

    var body: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(spacing: Constants.spacing), count: Constants.columnCount),
            spacing: Constants.spacing
        ) {
            ForEach(favorites) { favorite in
                NavigationLink {
                    ShowDetailView(show: favorite.showItem, service: service)
                } label: {
                    PosterView(url: favorite.posterURL)
                        .aspectRatio(Constants.posterAspectRatio, contentMode: .fit)
                        .clipShape(.rect(cornerRadius: Constants.posterCornerRadius))
                        .neumorphicShadow()
                        .spokenTitle(favorite.name) { locale in
                            AttributedString(viewModel.status(of: favorite, includesTime: true, in: locale) ?? "")
                        }
                }
                .buttonStyle(.plain)
                .disabled(isEditing)
                .overlay(alignment: .topLeading) {
                    if isEditing {
                        RemoveFavoriteButton(favorite: favorite, style: .badge)
                            .offset(x: Constants.badgeOffset, y: Constants.badgeOffset)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .contextMenu {
                    RemoveFavoriteButton(favorite: favorite)
                }
            }
        }
    }
}
