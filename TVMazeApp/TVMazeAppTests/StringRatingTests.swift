//
//  StringRatingTests.swift
//  TVMazeAppTests
//
//  Created by Alexandre Bevilacqua on 29.12.2026.
//

import Foundation
import Testing
@testable import TVMazeApp

@MainActor
struct StringRatingTests {
    @Test(arguments: [("en_US", "8.0"), ("fr_FR", "8,0")])
    func ratingText_usesTheLanguagesDecimalSeparator(language: String, expectedText: String) {
        #expect("8.0".ratingText(in: Locale(identifier: language)) == expectedText)
    }
}
