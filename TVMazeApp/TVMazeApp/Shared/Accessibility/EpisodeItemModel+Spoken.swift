//
//  EpisodeItemModel+Spoken.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 19.12.2026.
//

import Foundation

extension EpisodeItemModel {
    var spokenTitle: String? {
        hasTitle ? name : nil
    }

    func spokenCode(in locale: Locale) -> String {
        guard let number else { return String(localized: "Season \(String(season))", in: locale) }
        return String(localized: "Season \(String(season)), episode \(String(number))", in: locale)
    }

    func spokenRowDetails(in locale: Locale) -> AttributedString {
        let details = details(in: locale)
        return .spoken([
            number.map { AttributedString(String(localized: "Episode \(String($0))", in: locale)) },
            details.isEmpty ? nil : AttributedString(details),
            rating.map { AttributedString(String(localized: "Rating: \($0.ratingText(in: locale))", in: locale)) }
        ])
    }

    func spokenHeaderDetails(showName: String, in locale: Locale) -> AttributedString {
        .spoken([
            AttributedString(String(localized: "Show: \(showName)", in: locale)),
            AttributedString(spokenCode(in: locale))
        ])
    }
}
