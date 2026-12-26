//
//  AttributedString+Spoken.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 19.12.2026.
//

import Foundation

extension AttributedString {
    private enum Constants {
        static let pause = AttributedString(". ")
    }

    /// Joins what VoiceOver reads in one go, with a pause between the parts.
    static func spoken(_ parts: [AttributedString?]) -> AttributedString {
        parts.compactMap { $0 }.reduce(into: AttributedString()) { text, part in
            if !text.characters.isEmpty { text += Constants.pause }
            text += part
        }
    }

    static func role(_ role: String, in locale: Locale) -> AttributedString {
        AttributedString(String(localized: "Role: \(role)", in: locale))
    }
}
