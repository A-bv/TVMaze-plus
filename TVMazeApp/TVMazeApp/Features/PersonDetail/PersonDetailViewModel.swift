//
//  PersonDetailViewModel.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import Foundation
import Observation

@Observable
final class PersonDetailViewModel {
    private enum Constants {
        static let separator = " · "
    }

    enum DetailState: Equatable {
        case loading
        case loaded(PersonDetailItemModel)
        case failed(LoadingFailure)
    }

    private let service: TVMazeAPIService
    private let transformer = PersonDetailTransformer()

    private(set) var state: DetailState = .loading

    init(service: TVMazeAPIService) {
        self.service = service
    }

    var detail: PersonDetailItemModel? {
        guard case .loaded(let detail) = state else { return nil }
        return detail
    }

    func loadDetail(personID: Int) async {
        if case .loaded = state { return }
        state = .loading
        do {
            async let castCredits = service.fetchCastCredits(personID: personID)
            async let crewCredits = service.fetchCrewCredits(personID: personID)
            async let guestCredits = service.fetchGuestCredits(personID: personID)
            let detail = try await transformer.transform(
                castCredits: castCredits,
                crewCredits: crewCredits,
                guestCredits: guestCredits)
            if Task.isCancelled { return }
            state = .loaded(detail)
        } catch {
            if Task.isCancelled { return }
            state = .failed(LoadingFailure(error))
        }
    }

    func age(of person: PersonItemModel, now: Date = .now) -> Int? {
        guard let birthday = person.birthday else { return nil }
        return Calendar.current.dateComponents([.year], from: birthday, to: person.deathday ?? now).year
    }

    func subtitle(of person: PersonItemModel) -> String {
        facts(about: person, in: .current).joined(separator: Constants.separator)
    }

    /// The country is stored in the app's language, so it is only read in that language.
    func spokenFacts(about person: PersonItemModel, in locale: Locale) -> AttributedString {
        .spoken(facts(about: person, in: locale).map { AttributedString($0) })
    }

    private func facts(about person: PersonItemModel, in locale: Locale) -> [String] {
        let dateStyle = Date.FormatStyle(date: .long, time: .omitted, locale: locale)
        return [
            person.birthday.map { String(localized: "Born \($0.formatted(dateStyle))", in: locale) },
            person.deathday.map { String(localized: "Died \($0.formatted(dateStyle))", in: locale) },
            locale.isAppLanguage ? person.country : nil
        ]
            .compactMap { $0 }
    }
}
