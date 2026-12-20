//
//  UpNextSection.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import ParallaxKit
import SwiftUI

struct UpNextSection: View {
    private enum Constants {
        static let title = String(localized: "Up next")
        static let height: CGFloat = 200
        static let horizontalBleed: CGFloat = -16
        static let textSpacing: CGFloat = 3
        static let lineLimit = 2
        static let shadeOpacity = 0.85
    }

    let upNext: [UpNextItemModel]

    @Environment(\.tvMazeService) private var service
    @Environment(\.accessibilityReduceMotion) private var reducesMotion
    @ScaledMetric(relativeTo: .title3) private var height = Constants.height

    var body: some View {
        DetailSection(title: Constants.title) {
            carousel
        }
    }

    private var carousel: some View {
        ParallaxCarousel(upNext, style: .card(reducesMotion: reducesMotion)) { item in
            PosterView(url: item.backgroundURL)
        } overlay: { item in
            NavigationLink {
                EpisodeDetailView(episode: item.episode, show: item.show, service: service)
            } label: {
                card(for: item)
                    .spokenTitle(item.show.name) { spokenDetails(of: item, in: $0) }
            }
            .buttonStyle(.plain)
            .accessibilityInputLabels([item.show.name])
        }
        .frame(height: height)
        .padding(.horizontal, Constants.horizontalBleed)
    }

    private func spokenDetails(of item: UpNextItemModel, in locale: Locale) -> AttributedString {
        .spoken([
            AttributedString(item.airDate.formatted(.dateTime.weekday(.wide).day().month(.wide).hour().minute().locale(locale))),
            AttributedString(item.episode.spokenCode(in: locale))
        ])
    }

    private func card(for item: UpNextItemModel) -> some View {
        VStack(alignment: .leading) {
            GlassChip(text: item.airDate.formatted(.dateTime.weekday().day().month().hour().minute()))
                .foregroundStyle(.white)
            Spacer()
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(item.show.name)
                    .font(.title3.weight(.bold))
                Text(verbatim: item.episode.label)
                    .font(.footnote.weight(.medium))
                    .lineLimit(Constants.lineLimit)
            }
            .foregroundStyle(.white)
        }
        .multilineTextAlignment(.leading)
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background {
            LinearGradient(
                colors: [.clear, .black.opacity(Constants.shadeOpacity)],
                startPoint: .center,
                endPoint: .bottom)
        }
        .contentShape(.rect)
    }
}
