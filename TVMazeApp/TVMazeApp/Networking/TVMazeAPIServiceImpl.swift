//
//  TVMazeAPIServiceImpl.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 30.09.2026.
//

import Foundation

final class TVMazeAPIServiceImpl: TVMazeAPIService {
    private enum Constants {
        static let successCode = 200
        static let tooManyRequestsCode = 429
        static let serverErrorCodes = 500...599
        static let retryDelay = Duration.seconds(3)
        static let baseURL = "https://api.tvmaze.com"
        static let showSearchPath = "/search/shows"
        static let peopleSearchPath = "/search/people"
        static let searchQueryName = "q"
        static let showPath = "/shows/"
        static let showEmbeds = ["seasons", "episodes", "cast", "crew", "images", "akas"]
        static let episodePath = "/episodes/"
        static let episodeEmbeds = ["guestcast", "guestcrew"]
        static let embedQueryName = "embed[]"
        static let singleEmbedQueryName = "embed"
        static let personPath = "/people/"
        static let castCreditsPath = "/castcredits"
        static let crewCreditsPath = "/crewcredits"
        static let guestCreditsPath = "/guestcastcredits"
        static let showEmbed = "show"
        static let episodeEmbed = "episode"
        static let upNextEmbeds = ["nextepisode", "images"]
        static let schedulePath = "/schedule"
        static let webSchedulePath = "/schedule/web"
        static let dateQueryName = "date"
        static let countryQueryName = "country"
    }

    private let session: DataSession
    private let retryDelay: Duration

    init(session: DataSession = URLSession.shared, retryDelay: Duration = Constants.retryDelay) {
        self.session = session
        self.retryDelay = retryDelay
    }

    func fetchShows(name: String) async throws -> [ShowSearchModel] {
        try await fetch(
            path: Constants.showSearchPath,
            queryItems: [URLQueryItem(name: Constants.searchQueryName, value: name)])
    }

    func fetchShow(id: Int) async throws -> ShowDetailModel {
        try await fetch(path: Constants.showPath + String(id), queryItems: embedQueryItems(Constants.showEmbeds))
    }

    func fetchEpisode(id: Int) async throws -> EpisodeDetailModel {
        try await fetch(path: Constants.episodePath + String(id), queryItems: embedQueryItems(Constants.episodeEmbeds))
    }

    func fetchPeople(name: String) async throws -> [PersonSearchModel] {
        try await fetch(
            path: Constants.peopleSearchPath,
            queryItems: [URLQueryItem(name: Constants.searchQueryName, value: name)])
    }

    func fetchCastCredits(personID: Int) async throws -> [PersonCastCreditModel] {
        try await fetchPersonCredits(personID: personID, path: Constants.castCreditsPath, embed: Constants.showEmbed)
    }

    func fetchCrewCredits(personID: Int) async throws -> [PersonCrewCreditModel] {
        try await fetchPersonCredits(personID: personID, path: Constants.crewCreditsPath, embed: Constants.showEmbed)
    }

    func fetchGuestCredits(personID: Int) async throws -> [PersonGuestCreditModel] {
        try await fetchPersonCredits(personID: personID, path: Constants.guestCreditsPath, embed: Constants.episodeEmbed)
    }

    func fetchSchedule(date: Date, countryCode: String) async throws -> Answer<[ScheduleEpisodeModel]> {
        try await fetchAnswer(
            path: Constants.schedulePath,
            queryItems: [
                URLQueryItem(name: Constants.dateQueryName, value: formatDay(date)),
                URLQueryItem(name: Constants.countryQueryName, value: countryCode)
            ])
    }

    func fetchWebSchedule(date: Date) async throws -> Answer<[ScheduleEpisodeModel]> {
        try await fetchAnswer(
            path: Constants.webSchedulePath,
            queryItems: [URLQueryItem(name: Constants.dateQueryName, value: formatDay(date))])
    }

    func fetchUpNext(showID: Int) async throws -> Answer<ShowUpNextModel> {
        try await fetchAnswer(path: Constants.showPath + String(showID), queryItems: embedQueryItems(Constants.upNextEmbeds))
    }

    private func formatDay(_ date: Date) -> String {
        date.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
    }

    private func fetchPersonCredits<Model: Decodable & Sendable>(personID: Int, path: String, embed: String) async throws -> Model {
        try await fetch(
            path: Constants.personPath + String(personID) + path,
            queryItems: [URLQueryItem(name: Constants.singleEmbedQueryName, value: embed)])
    }

    private func embedQueryItems(_ embeds: [String]) -> [URLQueryItem] {
        embeds.map { URLQueryItem(name: Constants.embedQueryName, value: $0) }
    }

    private func fetch<Model: Decodable & Sendable>(path: String, queryItems: [URLQueryItem]) async throws -> Model {
        try await fetchAnswer(path: path, queryItems: queryItems).model
    }

    private func fetchAnswer<Model: Decodable & Sendable>(path: String, queryItems: [URLQueryItem]) async throws -> Answer<Model> {
        guard let endpoint = URL(string: Constants.baseURL + path) else {
            throw TVMazeAPIServiceError.invalidURL
        }

        let url = endpoint.appending(queryItems: queryItems)
        let answer = try await data(from: url)
        return Answer(model: try await decode(answer.model), isCached: answer.isCached)
    }

    @concurrent
    private nonisolated func decode<Model: Decodable & Sendable>(_ data: Data) async throws -> Model {
        do {
            return try JSONDecoder().decode(Model.self, from: data)
        } catch {
            throw TVMazeAPIServiceError.decodingError
        }
    }

    private func data(from url: URL) async throws -> Answer<Data> {
        do {
            return Answer(model: try await load(URLRequest(url: url)), isCached: false)
        } catch where canUseCache(after: error) {
            guard let cachedData = try? await load(URLRequest(url: url, cachePolicy: .returnCacheDataDontLoad)) else {
                throw error
            }
            return Answer(model: cachedData, isCached: true)
        }
    }

    private func canUseCache(after error: Error) -> Bool {
        if let error = error as? URLError {
            return error.code != .cancelled
        }
        return error as? TVMazeAPIServiceError == .unavailable
    }

    /// TVmaze asks its clients to wait a little, then try again, when they send too many requests.
    private func load(_ request: URLRequest, canRetry: Bool = true) async throws -> Data {
        let (data, response) = try await session.data(for: request)
        switch (response as? HTTPURLResponse)?.statusCode {
        case Constants.successCode:
            return data
        case Constants.tooManyRequestsCode where canRetry:
            try await Task.sleep(for: retryDelay)
            return try await load(request, canRetry: false)
        case Constants.tooManyRequestsCode, .some(Constants.serverErrorCodes):
            throw TVMazeAPIServiceError.unavailable
        default:
            throw TVMazeAPIServiceError.invalidResponse
        }
    }
}
