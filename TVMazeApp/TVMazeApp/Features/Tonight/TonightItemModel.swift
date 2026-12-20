//
//  TonightItemModel.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import Foundation

struct TonightItemModel: Equatable {
    let pick: ScheduleItemModel?
    let isPickOnTV: Bool
    let streaming: [ScheduleItemModel]
    let timeSlots: [TimeSlotItemModel]
    let timeZone: TimeZone
    let timeZoneName: String

    var pickAirTime: String? {
        pickTime(in: .current).map { "\($0) \(timeZoneName)" }
    }

    func spokenPickAirTime(in locale: Locale) -> String? {
        pickTime(in: locale).map { String(localized: "\($0), in the \(spokenTimeZoneName(in: locale))", in: locale) }
    }

    /// VoiceOver would skip the sign or read it as a dash.
    func spokenTimeZoneName(in locale: Locale) -> String {
        let offset = timeZoneName
            .replacing("-", with: String(localized: " minus ", in: locale))
            .replacing("+", with: String(localized: " plus ", in: locale))
        return String(localized: "\(offset) time zone", in: locale)
    }

    private func pickTime(in locale: Locale) -> String? {
        guard isPickOnTV, let airDate = pick?.episode.airDate else { return nil }
        return airDate.formatted(Date.FormatStyle(locale: locale, timeZone: timeZone).hour().minute())
    }
}

struct ScheduleItemModel: Identifiable, Equatable {
    let show: ShowItemModel
    let episode: EpisodeItemModel

    var id: Int { episode.id }
}

struct TimeSlotItemModel: Identifiable, Equatable {
    let time: Date
    let entries: [ScheduleItemModel]

    var id: Date { time }
}

struct RegionItemModel: Identifiable, Equatable {
    private enum Constants {
        static let flagScalarOffset: UInt32 = 127397
    }

    let code: String

    var id: String { code }

    var name: String {
        Locale.current.localizedString(forRegionCode: code) ?? code
    }

    var flag: String {
        String(String.UnicodeScalarView(code.unicodeScalars.compactMap {
            UnicodeScalar(Constants.flagScalarOffset + $0.value)
        }))
    }
}
