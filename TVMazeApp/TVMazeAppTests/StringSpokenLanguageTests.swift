//
//  StringSpokenLanguageTests.swift
//  TVMazeAppTests
//
//  Created by Alexandre Bevilacqua on 19.12.2026.
//

import Foundation
import Testing
@testable import TVMazeApp

@MainActor
struct StringSpokenLanguageTests {
    @Test(arguments: [
        ("A Date with Fate", "en"),
        ("Executive Producer", "en"),
        ("60 Minutes", "en"),
        ("Alcatraz", "en"),
        ("Top Chef", "en"),
        ("Dix pour cent", "fr"),
        ("Aucun résumé disponible.", "fr")
    ])
    func detectLanguage_inFrenchApp_picksEnglishOrFrench(text: String, expectedLanguage: String) {
        #expect(text.detectLanguage(in: Locale(identifier: "fr_FR")) == expectedLanguage)
    }

    @Test func detectLanguage_withAnotherAlphabet_isUnknown() {
        #expect("Разделение".detectLanguage(in: Locale(identifier: "fr_FR")) == nil)
    }

    @Test func firstWithLanguage_forADate_usesTheShowName() {
        #expect(String?.firstWithLanguage("31/12/2026", "EastEnders") == "EastEnders")
        #expect(String?.firstWithLanguage("Auld Lang Syne", "EastEnders") == "Auld Lang Syne")
        #expect(String?.firstWithLanguage("31/12/2026", nil) == nil)
    }
}
