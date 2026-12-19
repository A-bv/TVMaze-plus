//
//  TonightView.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import ParallaxKit
import SwiftData
import SwiftUI

struct TonightView: View {
    private enum Constants {
        static let title = String(localized: "Guide")
        static let streamingTitle = String(localized: "New on streaming")
        static let settingsTitle = String(localized: "Settings")
        static let settingsIcon = "gearshape"
        static let sectionSpacing: CGFloat = 32
        static let contentTopPadding: CGFloat = 24
    }

    @Environment(\.tvMazeService) private var service
    @State private var viewModel: TonightViewModel
    @State private var isShowingSettings = false

    init(service: TVMazeAPIService) {
        _viewModel = State(initialValue: TonightViewModel(service: service))
    }

    var body: some View {
        NavigationStack {
            HeroScrollView(
                imageURL: viewModel.pick?.show.largePosterURL,
                contentTopPadding: Constants.contentTopPadding
            ) { scrollOffset in
                header(scrollOffset: scrollOffset)
            } content: {
                VStack(alignment: .leading, spacing: Constants.sectionSpacing) {
                    DayStrip(days: viewModel.days, selectedDay: $viewModel.selectedDay)
                    sections
                    AttributionFooter()
                }
                .padding([.horizontal, .bottom])
            }
            .background(.surface)
            .heroNavigationBar(title: Constants.title)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(Constants.settingsTitle, systemImage: Constants.settingsIcon) {
                        isShowingSettings = true
                    }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.glass(.clear))
                    .buttonBorderShape(.circle)
                }
                .sharedBackgroundVisibility(.hidden)
            }
            .sheet(isPresented: $isShowingSettings) {
                SettingsView(regions: viewModel.regions, countryCode: $viewModel.countryCode)
            }
            .task(id: viewModel.request) {
                await viewModel.loadSchedule()
            }
        }
    }

    @ViewBuilder
    private func header(scrollOffset: CGFloat) -> some View {
        if case .loaded(let tonight) = viewModel.state, let pick = tonight.pick {
            NavigationLink {
                EpisodeDetailView(episode: pick.episode, show: pick.show, service: service)
            } label: {
                TonightHero(
                    pick: pick,
                    eyebrow: viewModel.pickTitle,
                    timeZone: tonight.timeZone,
                    timeZoneName: tonight.isPickOnTV ? tonight.timeZoneName : nil,
                    scrollOffset: scrollOffset)
            }
            .buttonStyle(.plain)
        } else {
            StretchyHeaderTitle(title: Constants.title, scrollOffset: scrollOffset)
        }
    }

    @ViewBuilder
    private var sections: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity)
        case .failed:
            LoadingErrorView {
                await viewModel.loadSchedule()
            }
        case .loaded(let tonight):
            if !tonight.streaming.isEmpty {
                DetailSection(title: Constants.streamingTitle) {
                    ShowCarousel(items: tonight.streaming, show: \.show, caption: streamingCaption(for:)) { entry in
                        EpisodeDetailView(episode: entry.episode, show: entry.show, service: service)
                    }
                }
            }
            TimelineSection(
                title: viewModel.timelineTitle,
                regionName: viewModel.region.name,
                timeZone: tonight.timeZone,
                timeZoneName: tonight.timeZoneName,
                timeSlots: tonight.timeSlots)
        }
    }

    private func streamingCaption(for entry: ScheduleItemModel) -> Text {
        let caption = viewModel.caption(for: entry)
        return Text(caption).accessibilityLabel(entry.episode.spellingOutCode(in: caption))
    }
}

#Preview {
    TonightView(service: TVMazeAPIServiceImpl())
        .modelContainer(for: SavedShowModel.self, inMemory: true)
}
