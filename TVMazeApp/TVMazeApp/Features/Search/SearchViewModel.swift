//
//  SearchViewModel.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 30.09.2026.
//

import Observation
import Foundation

@Observable
final class SearchViewModel {

    enum SearchScope: CaseIterable {
        case shows
        case people
    }

    enum SearchState: Equatable {
        case idle
        case loading
        case loaded(shows: [ShowItemModel], entry: String)
        case loadedPeople(people: [PersonItemModel], entry: String)
        case failed(LoadingFailure)
    }

    private let service: TVMazeAPIService
    private let transformer = ShowTransformer()
    private let personTransformer = PersonTransformer()

    private(set) var state: SearchState = .idle

    init(service: TVMazeAPIService) {
        self.service = service
    }

    var announcement: String? {
        switch state {
        case .idle, .failed: nil
        case .loading: String(localized: "Loading")
        case .loaded(let shows, _): String(localized: "\(shows.count) results")
        case .loadedPeople(let people, _): String(localized: "\(people.count) results")
        }
    }

    func search(entry: String, scope: SearchScope) async {
        guard !entry.isEmpty else {
            state = .idle
            return
        }
        switch scope {
        case .shows:
            await loadShows(entry: entry)
        case .people:
            await loadPeople(entry: entry)
        }
    }

    func loadShows(entry: String) async {
        guard !entry.isEmpty else { return }
        if case .loaded(_, entry) = state { return }
        state = .loading
        do {
            let results = try await service.fetchShows(name: entry)
            if Task.isCancelled { return }
            state = .loaded(shows: results.map { transformer.transform($0.show) }, entry: entry)
        } catch {
            if Task.isCancelled { return }
            state = .failed(LoadingFailure(error))
        }
    }

    func loadPeople(entry: String) async {
        guard !entry.isEmpty else { return }
        if case .loadedPeople(_, entry) = state { return }
        state = .loading
        do {
            let results = try await service.fetchPeople(name: entry)
            if Task.isCancelled { return }
            state = .loadedPeople(people: results.map { personTransformer.transform($0.person) }, entry: entry)
        } catch {
            if Task.isCancelled { return }
            state = .failed(LoadingFailure(error))
        }
    }
}
