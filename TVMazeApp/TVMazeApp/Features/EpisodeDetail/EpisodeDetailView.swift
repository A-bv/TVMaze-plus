//
//  EpisodeDetailView.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import ParallaxKit
import SwiftData
import SwiftUI

struct EpisodeDetailView: View {
    private enum Constants {
        static let sectionSpacing: CGFloat = 32
        static let separator = " · "
        static let ratingTitle = String(localized: "Rating")
        static let ratingIcon = "star.fill"
        static let runtimeTitle = String(localized: "Runtime")
        static let airDateTitle = String(localized: "Air date")
        static let guestCastTitle = String(localized: "Guest cast")
    }

    let showName: String
    let fallbackImageURL: URL?
    let show: ShowItemModel?

    @Environment(\.tvMazeService) private var service
    @State private var viewModel: EpisodeDetailViewModel

    init(episode: EpisodeItemModel, episodes: [EpisodeItemModel], showName: String, fallbackImageURL: URL?, service: TVMazeAPIService) {
        self.showName = showName
        self.fallbackImageURL = fallbackImageURL
        show = nil
        _viewModel = State(initialValue: EpisodeDetailViewModel(episode: episode, episodes: episodes, service: service))
    }

    init(episode: EpisodeItemModel, show: ShowItemModel, service: TVMazeAPIService) {
        showName = show.name
        fallbackImageURL = show.largePosterURL
        self.show = show
        _viewModel = State(initialValue: EpisodeDetailViewModel(episode: episode, episodes: [episode], service: service))
    }

    var body: some View {
        let episode = viewModel.episode

        HeroScrollView(imageURL: episode.largeImageURL ?? fallbackImageURL, previewURL: episode.imageURL ?? show?.posterURL) { scrollOffset in
            StretchyHeaderTitle(
                title: episode.name,
                subtitle: "\(showName)\(Constants.separator)\(episode.code)",
                scrollOffset: scrollOffset)
            .spokenTitle(episode.spokenTitle, showName: showName) { episode.spokenHeaderDetails(showName: showName, in: $0) }
            .heroShade()
        } content: {
            VStack(alignment: .leading, spacing: Constants.sectionSpacing) {
                tiles
                if let show {
                    ShowLinkRow(show: show)
                }
                if let summary = episode.summary {
                    SummaryText(summary: summary)
                }
                guests
                AroundEpisodeSection(
                    previous: viewModel.previousEpisode,
                    next: viewModel.nextEpisode,
                    fallbackImageURL: fallbackImageURL
                ) { neighbor in
                    viewModel.select(neighbor)
                }
                AttributionFooter()
            }
            .padding([.horizontal, .bottom])
        }
        .id(episode.id)
        .background(.surface)
        .heroNavigationBar(title: episode.name, showName: showName)
        .onChange(of: episode.id) {
            AccessibilityNotification.ScreenChanged().post()
        }
        .task(id: episode.id) {
            await viewModel.loadGuests()
        }
    }

    private var tiles: some View {
        let episode = viewModel.episode

        return AdaptiveRow {
            StatTile(
                title: Constants.ratingTitle,
                value: episode.rating?.ratingText(),
                icon: Constants.ratingIcon)
            StatTile(
                title: Constants.runtimeTitle,
                value: episode.runtime?.runtimeText)
            StatTile(
                title: Constants.airDateTitle,
                value: episode.airDate?.formatted(.dateTime.day().month(.abbreviated).year()))
        }
    }

    @ViewBuilder
    private var guests: some View {
        switch viewModel.state {
        case .loading:
            LoadingIndicator()
                .frame(maxWidth: .infinity)
        case .failed(let failure):
            LoadingErrorView(failure: failure) {
                await viewModel.loadGuests()
            }
        case .loaded(let guests):
            if !guests.cast.isEmpty {
                CreditsCarousel(title: Constants.guestCastTitle, credits: guests.cast) { person in
                    PersonDetailView(person: person, service: service)
                }
            }
            if !guests.crew.isEmpty {
                CrewSection(crew: guests.crew) { person in
                    PersonDetailView(person: person, service: service)
                }
            }
        }
    }
}

#Preview {
    let episode = EpisodeItemModel(
        id: 2939707,
        name: "Chikhai Bardo",
        season: 2,
        number: 7,
        airDate: Date(timeIntervalSince1970: 1740744000),
        runtime: 50,
        rating: "7.7",
        imageURL: nil,
        largeImageURL: URL(string: "https://static.tvmaze.com/uploads/images/original_untouched/556/1392078.jpg"),
        summary: "An old romance intersects with a deadly present threat.")

    NavigationStack {
        EpisodeDetailView(episode: episode, episodes: [episode], showName: "Severance", fallbackImageURL: nil, service: TVMazeAPIServiceImpl())
    }
    .modelContainer(for: SavedShowModel.self, inMemory: true)
}
