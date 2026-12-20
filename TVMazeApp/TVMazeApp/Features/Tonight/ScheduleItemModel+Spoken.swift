//
//  ScheduleItemModel+Spoken.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 19.12.2026.
//

import Foundation

extension ScheduleItemModel {
    func spokenDetails(in locale: Locale) -> AttributedString {
        let season = String(episode.season)
        guard let channel = show.channel else { return AttributedString(String(localized: "Season \(season)", in: locale)) }
        return AttributedString(String(localized: "Season \(season) on \(channel)", in: locale))
    }
}
