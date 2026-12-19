//
//  CountryLocalizedNameTests.swift
//  TVMazeAppTests
//
//  Created by Alexandre Bevilacqua on 19.12.2026.
//

import Foundation
import Testing
@testable import TVMazeApp

@MainActor
struct CountryLocalizedNameTests {
    @Test(arguments: [("en_US", "United States"), ("fr_FR", "États-Unis")])
    func localizedName_followsTheLocale(identifier: String, expectedName: String) {
        let country = Country(name: "United States", code: "US", timezone: "America/New_York")

        #expect(country.localizedName(in: Locale(identifier: identifier)) == expectedName)
    }
}
