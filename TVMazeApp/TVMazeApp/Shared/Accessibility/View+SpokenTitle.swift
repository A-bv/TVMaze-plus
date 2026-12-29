//
//  View+SpokenTitle.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 20.12.2026.
//

import SwiftUI

extension View {
    /// Reads a title with its details in one go. Without a title, or with one that has no words, such as a date,
    /// the show's name gives the language.
    func spokenTitle(_ title: String?, showName: String? = nil, details: (Locale) -> AttributedString) -> some View {
        spokenLabel(languageOf: .firstWithLanguage(title, showName)) { locale in
            .spoken([title.map { AttributedString($0) }, details(locale)])
        }
    }

    /// VoiceOver reads each element with a single voice. When a title is in another language than the app's,
    /// the whole element is read in the title's language, as the app would read it in that language.
    /// On a button, it goes on the label, so the page the button opens keeps the app's language.
    func spokenLabel(languageOf title: String?, _ label: (Locale) -> AttributedString) -> some View {
        let locale = title?.spokenLocale ?? .current
        return accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(label(locale)))
            .environment(\.locale, locale)
    }
}
