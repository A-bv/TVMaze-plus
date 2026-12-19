//
//  String+SpokenLanguage.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 19.12.2026.
//

import Foundation
import NaturalLanguage

extension String {
    private static let recognizer = NLLanguageRecognizer()
    private static var knownLanguages: [String: String?] = [:]

    var inSpokenLanguage: AttributedString {
        var text = AttributedString(self)
        text.languageIdentifier = spokenLanguage
        return text
    }

    var spokenLanguage: String? {
        if let known = Self.knownLanguages[self] { return known }
        let language = detectLanguage(in: .current)
        Self.knownLanguages[self] = .some(language)
        return language
    }

    func detectLanguage(in locale: Locale) -> String? {
        let recognizer = Self.recognizer
        recognizer.reset()
        let appLanguage = locale.language.languageCode.map { NLLanguage($0.identifier) }
        recognizer.languageConstraints = [.english, appLanguage].compactMap { $0 }
        recognizer.processString(self)
        return recognizer.dominantLanguage?.rawValue
    }
}
