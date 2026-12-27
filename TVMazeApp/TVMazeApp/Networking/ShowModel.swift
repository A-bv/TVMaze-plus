//
//  ShowModel.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

nonisolated struct Show: Decodable, Equatable {
    let id: Int
    let url: String
    let name: String
    let type: String
    let language: String?
    let genres: [String]
    let status: String
    let averageRuntime: Int?
    let premiered: String?
    let ended: String?
    let officialSite: String?
    let rating: Rating
    let weight: Int
    let network: Channel?
    let webChannel: Channel?
    let image: ImageLinks?
    let summary: String?
    let updated: Int
}

nonisolated struct Channel: Decodable, Equatable {
    let name: String
    let country: Country?
}

nonisolated struct Country: Decodable, Equatable {
    let name: String
    let code: String
    let timezone: String
}

nonisolated struct ImageLinks: Decodable, Equatable {
    let medium: String
    let original: String
}

nonisolated struct Rating: Decodable, Equatable {
    let average: Double?
}
