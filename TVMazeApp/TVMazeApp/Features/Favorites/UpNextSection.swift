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
        static let shadeFadeHeight: CGFloat = 48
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
        VStack(alignment: .leading, spacing: 0) {
            GlassChip(text: item.airDate.formatted(.dateTime.weekday().day().month().hour().minute()))
                .foregroundStyle(.white)
                .padding([.top, .horizontal])
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(item.show.name)
                    .font(.title3.weight(.bold))
                Text(verbatim: item.episode.label)
                    .font(.footnote.weight(.medium))
                    .lineLimit(Constants.lineLimit)
            }
            .foregroundStyle(.white)
            .padding([.horizontal, .bottom])
            .frame(maxWidth: .infinity, alignment: .leading)
            .background { shade }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .contentShape(.rect)
    }

    private var shade: some View {
        let color = Color.black.opacity(Constants.shadeOpacity)
        return VStack(spacing: 0) {
            LinearGradient(colors: [.clear, color], startPoint: .top, endPoint: .bottom)
                .frame(height: Constants.shadeFadeHeight)
            color
        }
        .padding(.top, -Constants.shadeFadeHeight)
    }
}
