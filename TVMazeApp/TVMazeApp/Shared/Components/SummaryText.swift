//
//  SummaryText.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 20.12.2026.
//

import NeumorphicSwiftUI
import SwiftUI
import Translation

/// A summary that can be translated into the app's language on the iPhone itself, only when asked,
/// so the language is downloaded only by people who want it.
struct SummaryText: View {
    private enum Constants {
        static let spacing: CGFloat = 12
        static let translateTitle = String(localized: "Translate")
        static let originalTitle = String(localized: "Show original")
        static let translateIcon = "translate"
    }

    let summary: String

    @State private var translation: String?
    @State private var isShowingTranslation = false
    @State private var configuration: TranslationSession.Configuration?

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            Text(shownText)
                .spokenLanguage(of: shownText)
            if let language = translatableLanguage {
                Button(
                    isShowingTranslation ? Constants.originalTitle : Constants.translateTitle,
                    systemImage: Constants.translateIcon
                ) {
                    translate(from: language)
                }
                .font(.subheadline.weight(.semibold))
                .buttonStyle(NeumorphicButtonStyle())
            }
        }
        .translationTask(configuration) { @Sendable [summary] session in
            // Off the main actor, where the session lives.
            guard let response = try? await session.translate(summary) else { return }
            await show(response.targetText)
        }
    }

    private var shownText: String {
        isShowingTranslation ? translation ?? summary : summary
    }

    /// The summary's language, when it differs from the app's.
    private var translatableLanguage: String? {
        summary.isInAppLanguage ? nil : summary.spokenLanguage
    }

    private func show(_ translatedText: String) {
        translation = translatedText
        isShowingTranslation = true
    }

    private func translate(from language: String) {
        if translation != nil {
            isShowingTranslation.toggle()
        } else if configuration == nil {
            // Without a target, iOS picks one of the iPhone's languages, which may not be the app's.
            configuration = TranslationSession.Configuration(
                source: Locale.Language(identifier: language),
                target: Locale.current.language)
        } else {
            configuration?.invalidate()
        }
    }
}
