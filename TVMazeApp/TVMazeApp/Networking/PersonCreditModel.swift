//
//  PersonCreditModel.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

nonisolated struct PersonCastCreditModel: Decodable, Equatable {
    let links: CharacterLinks
    let embedded: EmbeddedShow

    private enum CodingKeys: String, CodingKey {
        case links = "_links"
        case embedded = "_embedded"
    }
}

nonisolated struct PersonCrewCreditModel: Decodable, Equatable {
    let type: String
    let embedded: EmbeddedShow

    private enum CodingKeys: String, CodingKey {
        case type
        case embedded = "_embedded"
    }
}

nonisolated struct PersonGuestCreditModel: Decodable, Equatable {
    let links: CharacterLinks
    let embedded: EmbeddedEpisode

    private enum CodingKeys: String, CodingKey {
        case links = "_links"
        case embedded = "_embedded"
    }
}

nonisolated struct CharacterLinks: Decodable, Equatable {
    let character: NamedLink
}

nonisolated struct NamedLink: Decodable, Equatable {
    let name: String
}

nonisolated struct EmbeddedShow: Decodable, Equatable {
    let show: Show
}

nonisolated struct EmbeddedEpisode: Decodable, Equatable {
    let episode: GuestEpisode
}

nonisolated struct GuestEpisode: Decodable, Equatable {
    let episode: Episode
    let links: ShowLinks

    private enum CodingKeys: String, CodingKey {
        case links = "_links"
    }

    init(from decoder: Decoder) throws {
        episode = try Episode(from: decoder)
        let container = try decoder.container(keyedBy: CodingKeys.self)
        links = try container.decode(ShowLinks.self, forKey: .links)
    }
}

nonisolated struct ShowLinks: Decodable, Equatable {
    let show: NamedLink
}
