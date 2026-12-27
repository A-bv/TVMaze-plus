//
//  ShowDetailModel.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

nonisolated struct ShowDetailModel: Decodable, Equatable {
    let show: Show
    let embedded: ShowEmbedded

    private enum CodingKeys: String, CodingKey {
        case embedded = "_embedded"
    }

    init(from decoder: Decoder) throws {
        show = try Show(from: decoder)
        let container = try decoder.container(keyedBy: CodingKeys.self)
        embedded = try container.decode(ShowEmbedded.self, forKey: .embedded)
    }
}

nonisolated struct ShowEmbedded: Decodable, Equatable {
    let seasons: [Season]
    let episodes: [Episode]
    let cast: [CastCredit]
    let crew: [CrewCredit]
    let images: [GalleryImage]
    let akas: [Aka]
}

nonisolated struct Season: Decodable, Equatable {
    let number: Int
}

nonisolated struct CastCredit: Decodable, Equatable {
    let person: Person
    let character: Character
}

nonisolated struct Character: Decodable, Equatable {
    let name: String
}

nonisolated struct CrewCredit: Decodable, Equatable {
    let type: String
    let person: Person
}

nonisolated struct GalleryImage: Decodable, Equatable {
    let id: Int
    let type: String?
    let resolutions: Resolutions
}

nonisolated struct Resolutions: Decodable, Equatable {
    let original: Resolution
}

nonisolated struct Resolution: Decodable, Equatable {
    let url: String
}

nonisolated struct Aka: Decodable, Equatable {
    let name: String
    let country: Country?
}
