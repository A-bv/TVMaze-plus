//
//  View+SpokenLanguage.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 20.12.2026.
//

import SwiftUI

extension View {
    /// Gives a whole element the language of a text, so VoiceOver reads it with the voice of that language.
    func spokenLanguage(of text: String) -> some View {
        environment(\.locale, text.spokenLocale)
    }
}
