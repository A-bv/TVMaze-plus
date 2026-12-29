//
//  TonightViewModel.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import Foundation
import Observation

@Observable
final class TonightViewModel {
    private enum Constants {
        static let dayCount = 7
        static let refreshInterval: TimeInterval = 3600
        static let fallbackCountryCode = "US"
        static let tonightTitle = String(localized: "On TV tonight")
        static let tonightPick = String(localized: "Tonight's pick")
        static let countryCodeKey = "countryCode"
        static let separator = " · "
        static let timeZoneNames = [
            "AU": "Australia/Sydney",
            "BE": "Europe/Brussels",
            "BR": "America/Sao_Paulo",
            "CA": "America/Toronto",
            "CN": "Asia/Shanghai",
            "DE": "Europe/Berlin",
            "DK": "Europe/Copenhagen",
            "FR": "Europe/Paris",
            "GB": "Europe/London",
            "JP": "Asia/Tokyo",
            "KR": "Asia/Seoul",
            "MX": "America/Mexico_City",
            "NL": "Europe/Amsterdam",
            "RU": "Europe/Moscow",
            "TR": "Europe/Istanbul",
            "US": "America/New_York"
        ]
    }

    enum TonightState: Equatable {
        case loading
        case loaded(TonightItemModel)
        case failed(LoadingFailure)
    }

    enum Source {
        case tv
        case streaming
    }

    struct ScheduleRequest: Equatable {
        let day: Date
        let countryCode: String
    }

    private let service: TVMazeAPIService
    private let defaults: UserDefaults
    private let transformer = TonightTransformer()

    private(set) var days: [Date]
    let regions: [RegionItemModel]
    var selectedDay: Date
    var countryCode: String {
        didSet {
            defaults.set(countryCode, forKey: Constants.countryCodeKey)
        }
    }
    private(set) var state: TonightState = .loading
    private(set) var failures: [Source: LoadingFailure] = [:]
    private var loadedRequest: ScheduleRequest?
    private var loadedAt = Date.distantPast

    init(
        service: TVMazeAPIService,
        defaults: UserDefaults = .standard,
        deviceCountryCode: String? = Locale.current.region?.identifier,
        now: Date = .now
    ) {
        self.service = service
        self.defaults = defaults
        let savedCountryCode = defaults.string(forKey: Constants.countryCodeKey)
        let coveredCountryCode = [savedCountryCode, deviceCountryCode]
            .compactMap { $0 }
            .first { Constants.timeZoneNames.keys.contains($0) } ?? Constants.fallbackCountryCode
        countryCode = coveredCountryCode
        regions = Constants.timeZoneNames.keys
            .map { RegionItemModel(code: $0) }
            .sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
        let today = Self.today(in: coveredCountryCode, now: now)
        days = Self.week(from: today)
        selectedDay = today
    }

    var isTonight: Bool {
        selectedDay == days.first
    }

    var timelineTitle: String {
        isTonight ? Constants.tonightTitle : String(localized: "On TV \(weekday(in: .current)) evening")
    }

    var pickTitle: String {
        isTonight ? Constants.tonightPick : String(localized: "Pick for \(weekday(in: .current))")
    }

    /// The suggestion, its show and its episode, read in one go.
    func spokenPick(in locale: Locale) -> AttributedString? {
        guard case .loaded(let tonight) = state, let pick = tonight.pick else { return nil }
        let kind = isTonight
            ? String(localized: "Suggestion for tonight", in: locale)
            : String(localized: "Suggestion for \(weekday(in: locale))", in: locale)
        let time = tonight.spokenPickAirTime(in: locale)
        return .spoken([
            AttributedString(time.map { String(localized: "\(kind) at \($0)", in: locale) } ?? kind),
            AttributedString(pick.show.name),
            pick.episode.spokenTitle.map { AttributedString(String(localized: "Episode: \($0)", in: locale)) }
        ])
    }

    var request: ScheduleRequest {
        ScheduleRequest(day: selectedDay, countryCode: countryCode)
    }

    var region: RegionItemModel {
        RegionItemModel(code: countryCode)
    }

    var pick: ScheduleItemModel? {
        guard case .loaded(let tonight) = state else { return nil }
        return tonight.pick
    }

    private func weekday(in locale: Locale) -> String {
        selectedDay.formatted(Date.FormatStyle(locale: locale).weekday(.wide))
    }

    func caption(for entry: ScheduleItemModel) -> String {
        [entry.show.channel, entry.episode.code]
            .compactMap { $0 }
            .joined(separator: Constants.separator)
    }

    /// Loads the listings. Old ones stay on screen while they are refreshed, and cached ones are refreshed next time.
    func loadSchedule(now: Date = .now) async {
        updateDays(now: now)
        let request = request
        let isRefresh = loadedRequest == request
        if isRefresh, now.timeIntervalSince(loadedAt) < Constants.refreshInterval { return }
        if !isRefresh {
            loadedRequest = nil
            state = .loading
        }
        async let tvResult = result(of: { try await service.fetchSchedule(date: request.day, countryCode: request.countryCode) })
        async let streamingResult = result(of: { try await service.fetchWebSchedule(date: request.day) })
        let (schedule, webSchedule) = await (tvResult, streamingResult)
        if Task.isCancelled || request != self.request { return }
        var failures: [Source: LoadingFailure] = [:]
        if case .failure(let error) = schedule {
            failures[.tv] = LoadingFailure(error)
        }
        if case .failure(let error) = webSchedule {
            failures[.streaming] = LoadingFailure(error)
        }
        if isRefresh, !failures.isEmpty { return }
        if let failure = failures[.tv], failures[.streaming] != nil {
            state = .failed(failure)
            return
        }
        let tv = try? schedule.get()
        let streaming = try? webSchedule.get()
        self.failures = failures
        state = .loaded(transformer.transform(
            schedule: tv?.model ?? [],
            webSchedule: streaming?.model ?? [],
            countryCode: request.countryCode))
        if failures.isEmpty {
            loadedRequest = request
            let isCached = [tv, streaming].contains { $0?.isCached == true }
            loadedAt = isCached ? .distantPast : now
        }
    }

    private func result(
        of load: () async throws -> Answer<[ScheduleEpisodeModel]>
    ) async -> Result<Answer<[ScheduleEpisodeModel]>, Error> {
        do {
            return .success(try await load())
        } catch {
            return .failure(error)
        }
    }

    private func updateDays(now: Date) {
        let today = Self.today(in: countryCode, now: now)
        let week = Self.week(from: today)
        guard week != days else { return }
        if isTonight || !week.contains(selectedDay) {
            selectedDay = today
        }
        days = week
    }

    private static func week(from today: Date) -> [Date] {
        (0..<Constants.dayCount).compactMap {
            Calendar.current.date(byAdding: .day, value: $0, to: today)
        }
    }

    /// The region's current day, which can be the day before or after the iPhone's.
    private static func today(in countryCode: String, now: Date) -> Date {
        var calendar = Calendar.current
        calendar.timeZone = Constants.timeZoneNames[countryCode].flatMap(TimeZone.init(identifier:)) ?? .current
        let day = calendar.dateComponents([.era, .year, .month, .day], from: now)
        return Calendar.current.date(from: day) ?? Calendar.current.startOfDay(for: now)
    }
}
