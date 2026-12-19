//
//  EpisodeItemModel.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import Foundation

struct EpisodeItemModel: Identifiable, Equatable {
    let id: Int
    let name: String
    let season: Int
    let number: Int?
    let airDate: Date?
    let runtime: Int?
    let rating: String?
    let imageURL: URL?
    let largeImageURL: URL?
    let summary: String?

    var code: String {
        guard let number else { return String(localized: "S\(String(season))") }
        return String(localized: "S\(String(season)) E\(String(number))")
    }

    var spokenCode: String {
        guard let number else { return String(localized: "Season \(String(season))") }
        return String(localized: "Season \(String(season)), episode \(String(number))")
    }

    var label: String {
        guard name.wholeMatch(of: /Episode \d+/) == nil else { return code }
        return "\(code) · \(name)"
    }

    var numberedName: String {
        guard let number else { return name }
        return "\(number) · \(name)"
    }

    var details: String {
        [airDate?.formatted(date: .abbreviated, time: .omitted), runtime?.runtimeText]
            .compactMap { $0 }
            .joined(separator: " · ")
    }

    func spoken(_ text: String, naming title: String? = nil) -> AttributedString {
        var spokenText = AttributedString(text.replacing(code, with: spokenCode))
        if let title, let range = spokenText.range(of: title) {
            spokenText[range].languageIdentifier = title.spokenLanguage
        }
        return spokenText
    }
}
