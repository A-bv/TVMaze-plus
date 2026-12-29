//
//  FavoritesViewModel.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import Foundation
import Observation

@Observable
final class FavoritesViewModel {
    private enum Constants {
        static let weekDayCount = 6
        static let simultaneousRequests = 4
        static let refreshInterval: TimeInterval = 3600
    }

    enum SortOrder: String, CaseIterable, Identifiable {
        case dateAdded
        case nextEpisode
        case name
        case rating

        var id: Self { self }

        var title: String {
            switch self {
            case .dateAdded: String(localized: "Date added")
            case .nextEpisode: String(localized: "Next episode")
            case .name: String(localized: "Name")
            case .rating: String(localized: "Rating")
            }
        }
    }

    private let service: TVMazeAPIService
    private let transformer = UpNextTransformer()
    private let showTransformer = ShowTransformer()
    private var loadDates: [Int: Date] = [:]
    private var cachedShowIDs: Set<Int> = []
    private var upNextByShow: [Int: UpNextItemModel] = [:]

    private(set) var upNext: [UpNextItemModel] = []
    private(set) var refreshedShows: [ShowItemModel] = []
    private(set) var hasRefreshFailed = false

    init(service: TVMazeAPIService) {
        self.service = service
    }

    /// Loads the shows never loaded, those loaded too long ago, and those read from the cache.
    func loadUpNext(showIDs: [Int], now: Date = .now) async {
        updateUpNext(showIDs: showIDs)
        hasRefreshFailed = false
        let outdatedShowIDs = showIDs.filter {
            cachedShowIDs.contains($0) || now.timeIntervalSince(loadDates[$0] ?? .distantPast) >= Constants.refreshInterval
        }
        await withTaskGroup(of: (Int, Answer<ShowUpNextModel>?).self) { group in
            for (index, showID) in outdatedShowIDs.enumerated() {
                if index >= Constants.simultaneousRequests, let (loadedID, answer) = await group.next() {
                    save(answer, showID: loadedID, showIDs: showIDs, now: now)
                }
                group.addTask { (showID, await self.fetchUpNext(showID: showID)) }
            }
            for await (showID, answer) in group {
                save(answer, showID: showID, showIDs: showIDs, now: now)
            }
        }
        if Task.isCancelled { return }
        hasRefreshFailed = outdatedShowIDs.contains { loadDates[$0] != now }
    }

    private func fetchUpNext(showID: Int) async -> Answer<ShowUpNextModel>? {
        try? await service.fetchUpNext(showID: showID)
    }

    private func save(_ answer: Answer<ShowUpNextModel>?, showID: Int, showIDs: [Int], now: Date) {
        guard let answer, !Task.isCancelled else { return }
        let show = showTransformer.transform(answer.model.show)
        loadDates[showID] = now
        if answer.isCached {
            cachedShowIDs.insert(showID)
        } else {
            cachedShowIDs.remove(showID)
        }
        upNextByShow[showID] = transformer.transform(answer.model)
        refreshedShows.removeAll { $0.id == show.id }
        refreshedShows.append(show)
        updateUpNext(showIDs: showIDs)
    }

    private func updateUpNext(showIDs: [Int]) {
        upNext = showIDs
            .compactMap { upNextByShow[$0] }
            .sorted { $0.airDate < $1.airDate }
    }

    func refresh(_ favorites: [SavedShowModel]) {
        for show in refreshedShows {
            guard let favorite = favorites.first(where: { $0.id == show.id }), favorite.showItem != show else { continue }
            favorite.update(from: show)
        }
    }

    func nextAirDate(of showID: Int) -> Date? {
        upNextByShow[showID]?.airDate
    }

    /// The stored status is in the app's language, so in another language only the next air date is given.
    func status(of favorite: SavedShowModel, includesTime: Bool = false, in locale: Locale = .current, now: Date = .now) -> String? {
        guard let airDate = nextAirDate(of: favorite.id) else { return locale.isAppLanguage ? favorite.status : nil }
        let lastWeekDay = Calendar.current.date(byAdding: .day, value: Constants.weekDayCount, to: now) ?? now
        let day: Date.FormatStyle = airDate < lastWeekDay
            ? .dateTime.weekday(.abbreviated)
            : .dateTime.day().month(.abbreviated)
        return airDate.formatted((includesTime ? day.hour().minute() : day).locale(locale))
    }

    func sorted(_ favorites: [SavedShowModel], by order: SortOrder) -> [SavedShowModel] {
        switch order {
        case .dateAdded:
            favorites.sorted { $0.savedAt > $1.savedAt }
        case .nextEpisode:
            favorites.sorted { nextAirDate(of: $0.id) ?? .distantFuture < nextAirDate(of: $1.id) ?? .distantFuture }
        case .name:
            favorites.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        case .rating:
            favorites.sorted { ratingValue(of: $0) > ratingValue(of: $1) }
        }
    }

    private func ratingValue(of favorite: SavedShowModel) -> Double {
        favorite.rating.flatMap(Double.init) ?? 0
    }
}
