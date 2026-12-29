//
//  String+SpokenLanguage.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 19.12.2026.
//

import Foundation
import NaturalLanguage

extension String {
    /// Short English titles can look French ("60 Minutes", "Alcatraz"), so another language has to be likely enough.
    private static let minimumConfidence = 0.9
    private static let recognizer = NLLanguageRecognizer()
    private static var knownLanguages: [String: String?] = [:]

    /// The language VoiceOver reads a title in, with the texts around it.
    var spokenLocale: Locale {
        isInAppLanguage ? .current : spokenLanguage.map(Locale.init(identifier:)) ?? .current
    }

    var isInAppLanguage: Bool {
        spokenLanguage.map { $0 == Locale.current.language.languageCode?.identifier } ?? true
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
        guard let language = recognizer.dominantLanguage else { return nil }
        let confidence = recognizer.languageHypotheses(withMaximum: 1)[language] ?? 0
        return confidence >= Self.minimumConfidence ? language.rawValue : NLLanguage.english.rawValue
    }
}

extension String? {
    /// A title that is only a date or a number has no language of its own.
    static func firstWithLanguage(_ texts: String?...) -> String? {
        texts.compactMap { $0 }.first { $0.spokenLanguage != nil }
    }
}
