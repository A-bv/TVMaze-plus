//
//  MockTVMazeAPIService.swift
//  TVMazeAppTests
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import Foundation
@testable import TVMazeApp

@MainActor
final class MockTVMazeAPIService: TVMazeAPIService {
    private let mockedShows: [ShowSearchModel]
    private let error: Error?
    var showDetail: ShowDetailModel?
    var episodeDetail: EpisodeDetailModel?
    var people: [PersonSearchModel] = []
    var castCredits: [PersonCastCreditModel] = []
    var crewCredits: [PersonCrewCreditModel] = []
    var guestCredits: [PersonGuestCreditModel] = []
    var schedules: [String: [ScheduleEpisodeModel]] = [:]
    var scheduleError: Error?
    var webScheduleError: Error?
    var webSchedule: [ScheduleEpisodeModel] = []
    var upNext: [Int: ShowUpNextModel] = [:]
    var isOffline = false
    var pausedShowID: Int?
    var pausedEpisodeID: Int?
    var pausedDay: Date?
    private(set) var fetchCallCount = 0
    private(set) var maxSimultaneousUpNextCount = 0
    private var simultaneousUpNextCount = 0
    private(set) var requestedCountryCodes: [String] = []
    private(set) var requestedEpisodeIDs: [Int] = []

    init(
        mockedShows: [ShowSearchModel] = [],
        error: Error? = nil
    ) {
        self.mockedShows = mockedShows
        self.error = error
    }

    func fetchShows(name: String) async throws -> [ShowSearchModel] {
        try respond(with: mockedShows)
    }

    func fetchShow(id: Int) async throws -> ShowDetailModel {
        try respond(with: showDetail)
    }

    func fetchEpisode(id: Int) async throws -> EpisodeDetailModel {
        requestedEpisodeIDs.append(id)
        while id == pausedEpisodeID {
            await Task.yield()
        }
        return try respond(with: episodeDetail)
    }

    func fetchPeople(name: String) async throws -> [PersonSearchModel] {
        try respond(with: people)
    }

    func fetchCastCredits(personID: Int) async throws -> [PersonCastCreditModel] {
        try respond(with: castCredits)
    }

    func fetchCrewCredits(personID: Int) async throws -> [PersonCrewCreditModel] {
        try respond(with: crewCredits)
    }

    func fetchGuestCredits(personID: Int) async throws -> [PersonGuestCreditModel] {
        try respond(with: guestCredits)
    }

    func fetchSchedule(date: Date, countryCode: String) async throws -> Answer<[ScheduleEpisodeModel]> {
        requestedCountryCodes.append(countryCode)
        while date == pausedDay {
            await Task.yield()
        }
        if let scheduleError { throw scheduleError }
        return Answer(model: try respond(with: schedules[countryCode, default: []]), isCached: isOffline)
    }

    func fetchWebSchedule(date: Date) async throws -> Answer<[ScheduleEpisodeModel]> {
        if let webScheduleError { throw webScheduleError }
        return Answer(model: try respond(with: webSchedule), isCached: isOffline)
    }

    func fetchUpNext(showID: Int) async throws -> Answer<ShowUpNextModel> {
        simultaneousUpNextCount += 1
        defer { simultaneousUpNextCount -= 1 }
        maxSimultaneousUpNextCount = max(maxSimultaneousUpNextCount, simultaneousUpNextCount)
        await Task.yield()
        while showID == pausedShowID, !Task.isCancelled {
            await Task.yield()
        }
        return Answer(model: try respond(with: upNext[showID]), isCached: isOffline)
    }

    private func respond<Model>(with model: Model?) throws -> Model {
        fetchCallCount += 1
        if let error {
            throw error
        }
        guard let model else {
            throw TVMazeAPIServiceError.invalidResponse
        }
        return model
    }
}
