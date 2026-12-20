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
        ("Dix pour cent", "fr"),
        ("Aucun résumé disponible.", "fr")
    ])
    func detectLanguage_inFrenchApp_picksEnglishOrFrench(text: String, expectedLanguage: String) {
        #expect(text.detectLanguage(in: Locale(identifier: "fr_FR")) == expectedLanguage)
    }

    @Test func detectLanguage_withAnotherAlphabet_isUnknown() {
        #expect("Разделение".detectLanguage(in: Locale(identifier: "fr_FR")) == nil)
    }
}
