//
//  TonightHero.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import SwiftUI

struct TonightHero: View {
    private enum Constants {
        static let ratingIcon = "star.fill"
        static let spacing: CGFloat = 8
        static let chipTopPadding: CGFloat = 6
        static let eyebrowKerning: CGFloat = 1.5
        static let horizontalPadding: CGFloat = 36
        static let bottomPadding: CGFloat = 76
        static let fadeOutDistance: CGFloat = 100
        /// Invisible to the eye, yet above zero, where VoiceOver would lose the pick.
        static let minimumOpacity = 0.01
    }

    let pick: ScheduleItemModel
    let eyebrow: String
    let airTime: String?
    let spokenDescription: (Locale) -> AttributedString?
    let scrollOffset: CGFloat

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            Text(eyebrow)
                .font(.caption.weight(.bold))
                .textCase(.uppercase)
                .kerning(Constants.eyebrowKerning)
            Text(pick.show.name)
                .font(.largeTitle.weight(.bold))
            Text(verbatim: pick.episode.label)
                .font(.subheadline)
            chips
                .padding(.top, Constants.chipTopPadding)
        }
        .foregroundStyle(.white)
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Constants.horizontalPadding)
        .padding(.bottom, Constants.bottomPadding)
        .heroShade()
        .contentShape(.rect)
        .opacity(max(Constants.minimumOpacity, min(1, 1 - abs(scrollOffset) / Constants.fadeOutDistance)))
        .spokenLabel(languageOf: pick.show.name) { spokenDescription($0) ?? AttributedString() }
        .accessibilityInputLabels([pick.show.name])
    }

    private var chips: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Constants.spacing))
            : AnyLayout(HStackLayout(spacing: Constants.spacing))
        return layout {
            chipList
        }
    }

    @ViewBuilder
    private var chipList: some View {
        if let rating = pick.show.rating {
            GlassChip(text: rating.ratingText(), icon: Constants.ratingIcon)
        }
        if let channel = pick.show.channel {
            GlassChip(text: channel)
        }
        if let airTime {
            GlassChip(text: airTime)
        }
    }
}
