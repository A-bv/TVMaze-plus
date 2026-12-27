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
        static let countryCodes = [
            "AU", "BE", "BR", "CA", "CN", "DE", "DK", "FR", "GB", "JP", "KR", "MX", "NL", "RU", "TR", "US"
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
            .first { Constants.countryCodes.contains($0) }
        countryCode = coveredCountryCode ?? Constants.fallbackCountryCode
        regions = Constants.countryCodes
            .map { RegionItemModel(code: $0) }
            .sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
        days = Self.week(from: now)
        selectedDay = Calendar.current.startOfDay(for: now)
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

    /// Loads the listings. Old ones stay on screen while they are refreshed.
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
        self.failures = failures
        state = .loaded(transformer.transform(
            schedule: (try? schedule.get()) ?? [],
            webSchedule: (try? webSchedule.get()) ?? [],
            countryCode: request.countryCode))
        if failures.isEmpty {
            loadedRequest = request
            loadedAt = now
        }
    }

    private func result(of load: () async throws -> [ScheduleEpisodeModel]) async -> Result<[ScheduleEpisodeModel], Error> {
        do {
            return .success(try await load())
        } catch {
            return .failure(error)
        }
    }

    private func updateDays(now: Date) {
        let week = Self.week(from: now)
        guard week != days, let today = week.first else { return }
        if isTonight || !week.contains(selectedDay) {
            selectedDay = today
        }
        days = week
    }

    private static func week(from now: Date) -> [Date] {
        let today = Calendar.current.startOfDay(for: now)
        return (0..<Constants.dayCount).compactMap {
            Calendar.current.date(byAdding: .day, value: $0, to: today)
        }
    }
}
