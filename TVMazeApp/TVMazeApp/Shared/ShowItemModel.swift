//
//  ShowItemModel.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 05.10.2026.
//

import Foundation

struct ShowItemModel: Identifiable, Equatable {
    let id: Int
    let name: String
    let posterURL: URL?
    let years: String
    let status: String
    let channel: String?
    /// Unknown for favorites saved by an older version, until they are refreshed.
    var isStreaming: Bool?
    let genres: String
    let rating: String?
    let largePosterURL: URL?
    let summary: String
    let type: String
    let language: String
    let websiteURL: URL?
    let lastUpdated: Date

    /// Where to watch the show: on TV or streaming, with the channel's name.
    func channelLabel(in locale: Locale = .current) -> String? {
        guard let channel, let isStreaming else { return channel }
        return isStreaming
            ? String(localized: "Streaming on \(channel)", in: locale)
            : String(localized: "On TV: \(channel)", in: locale)
    }
}
