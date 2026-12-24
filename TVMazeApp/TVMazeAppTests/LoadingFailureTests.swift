//
//  LoadingFailureTests.swift
//  TVMazeAppTests
//
//  Created by Alexandre Bevilacqua on 24.12.2026.
//

import Foundation
import Testing
@testable import TVMazeApp

@MainActor
struct LoadingFailureTests {
    @Test func failure_withoutNetwork_asksToCheckTheConnection() {
        let failure = LoadingFailure(URLError(.notConnectedToInternet))

        #expect(failure == .connection)
        #expect(failure.message == String(localized: "Check your internet connection."))
    }

    @Test(arguments: [TVMazeAPIServiceError.invalidResponse, .unavailable, .decodingError])
    func failure_fromTheAPI_saysThatTVmazeCannotAnswer(error: TVMazeAPIServiceError) {
        let failure = LoadingFailure(error)

        #expect(failure == .service)
        #expect(failure.message == String(localized: "TVmaze can't answer right now."))
    }
}
