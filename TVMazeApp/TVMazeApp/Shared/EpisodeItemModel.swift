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

    var label: String {
        hasTitle ? "\(code) · \(name)" : code
    }

    var hasTitle: Bool {
        name.wholeMatch(of: /Episode \d+/) == nil
    }

    var numberedName: String {
        guard let number else { return name }
        return "\(number) · \(name)"
    }

    var details: String {
        details(in: .current)
    }

    func details(in locale: Locale) -> String {
        [airDate?.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted, locale: locale)), runtime?.runtimeText(in: locale)]
            .compactMap { $0 }
            .joined(separator: " · ")
    }
}
