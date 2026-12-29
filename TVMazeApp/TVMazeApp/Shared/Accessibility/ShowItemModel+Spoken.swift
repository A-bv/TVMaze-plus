//
//  ShowItemModel+Spoken.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 19.12.2026.
//

import Foundation

extension ShowItemModel {
    func spokenRowDetails(detail: String? = nil, in locale: Locale) -> AttributedString {
        .spoken([
            AttributedString(years),
            spokenChannel(in: locale),
            spokenRating(in: locale),
            detail.map { AttributedString($0) }
        ])
    }

    /// The status is stored in the app's language, so it is only read in that language.
    func spokenHeaderDetails(in locale: Locale) -> AttributedString {
        .spoken([
            AttributedString(spokenYears(in: locale)),
            locale.isAppLanguage ? AttributedString(status) : nil,
            channelLabel(in: locale).map { AttributedString($0) }
        ])
    }

    private func spokenYears(in locale: Locale) -> String {
        let bounds = years.components(separatedBy: " – ")
        if bounds.count == 2 { return String(localized: "Aired from \(bounds[0]) to \(bounds[1])", in: locale) }
        return Int(years) == nil ? years : String(localized: "First aired in \(years)", in: locale)
    }

    private func spokenChannel(in locale: Locale) -> AttributedString? {
        channel.map { AttributedString(String(localized: "Channel: \($0)", in: locale)) }
    }

    private func spokenRating(in locale: Locale) -> AttributedString? {
        rating.map { AttributedString(String(localized: "Rating: \($0.ratingText(in: locale))", in: locale)) }
    }
}
