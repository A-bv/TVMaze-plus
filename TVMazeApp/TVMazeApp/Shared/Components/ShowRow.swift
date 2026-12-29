//
//  ShowRow.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import SwiftUI

struct ShowRow: View {
    private enum Constants {
        static let posterWidth: CGFloat = 62
        static let posterHeight: CGFloat = 88
        static let cornerRadius: CGFloat = 10
        static let spacing: CGFloat = 14
        static let textSpacing: CGFloat = 4
        static let padding: CGFloat = 6
        static let trailingSpace: CGFloat = 44
        static let ratingIcon = "star.fill"
    }

    let show: ShowItemModel
    /// What to add about the show, in the given language.
    var detail: (Locale) -> String? = { _ in nil }

    var body: some View {
        HStack(spacing: Constants.spacing) {
            PosterView(url: show.posterURL)
                .frame(width: Constants.posterWidth, height: Constants.posterHeight)
                .clipShape(.rect(cornerRadius: Constants.cornerRadius))

            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(show.name)
                    .font(.headline)
                    .foregroundStyle(Color.primary)
                if !show.years.isEmpty {
                    Text(show.years)
                }
                if let channel = show.channel {
                    Text(channel)
                }
                if let rating = show.rating {
                    Label(rating.ratingText(), systemImage: Constants.ratingIcon)
                        .labelStyle(.titleAndIcon)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tint)
                }
                if let detail = detail(.current) {
                    Text(detail)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Color.primary)
                }
            }
            .font(.subheadline)
            .foregroundStyle(.secondaryText)
            .multilineTextAlignment(.leading)

            Spacer(minLength: Constants.trailingSpace)
        }
        .padding(Constants.padding)
        .spokenTitle(show.name) { locale in
            show.spokenRowDetails(detail: detail(locale), in: locale)
        }
    }
}
