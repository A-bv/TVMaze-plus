//
//  SpokenBarItem.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 20.12.2026.
//

import SwiftUI

/// What VoiceOver reads in place of an item of the top of the screen: a section of its own, framed on the item,
/// read in the language of its title.
struct SpokenBarItem: View {
    private enum Constants {
        static let frameInset: CGFloat = -6
    }

    var title: String?
    let label: (Locale) -> AttributedString
    let traits: AccessibilityTraits
    let itemFrame: CGRect
    var action: (() -> Void)?

    @AccessibilityFocusState private var isFocused: Bool

    var body: some View {
        let frame = itemFrame.insetBy(dx: Constants.frameInset, dy: Constants.frameInset)
        let locale = title?.spokenLocale ?? .current
        let text = label(locale)
        VStack {
            Color.clear
                .spokenLabel(languageOf: title, label)
                .accessibilityAddTraits(traits)
                .accessibilityAction(.default) { action?() }
                .accessibilityFocused($isFocused)
        }
        .frame(width: max(0, frame.width), height: max(0, frame.height))
        .accessibilityElement(children: .contain)
        .position(x: frame.midX, y: frame.midY)
        .onChange(of: text) {
            // Says what loaded while VoiceOver was already here.
            guard isFocused else { return }
            var announcement = text
            announcement.languageIdentifier = locale.identifier
            AccessibilityNotification.Announcement(announcement).post()
        }
    }
}
