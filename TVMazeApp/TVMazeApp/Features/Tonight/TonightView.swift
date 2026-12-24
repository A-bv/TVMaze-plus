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
        static let spokenTitle = String(localized: "\(title) screen")
        static let streamingTitle = String(localized: "New on streaming")
        static let settingsTitle = String(localized: "Settings")
        static let settingsIcon = "gearshape"
        static let sectionSpacing: CGFloat = 32
        static let contentTopPadding: CGFloat = 24
        static let spokenSettingsTitle = String(localized: "App settings")
        static let titlePriority = 2.0
        static let settingsPriority = 1.0
    }

    @Environment(\.tvMazeService) private var service
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn
    @State private var viewModel: TonightViewModel
    @State private var isShowingSettings = false
    @State private var isShowingPick = false
    @State private var titleFrame = CGRect.zero
    @State private var settingsButtonFrame = CGRect.zero
    @State private var headerFrame = CGRect.zero
    @State private var contentTop: CGFloat = 0

    init(service: TVMazeAPIService) {
        _viewModel = State(initialValue: TonightViewModel(service: service))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                HeroScrollView(
                    imageURL: viewModel.pick?.show.largePosterURL,
                    contentTopPadding: Constants.contentTopPadding
                ) { scrollOffset in
                    header(scrollOffset: scrollOffset)
                        .accessibilityHidden(isVoiceOverOn)
                        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                            headerFrame = frame
                        }
                } content: {
                    VStack(alignment: .leading, spacing: Constants.sectionSpacing) {
                        DayStrip(days: viewModel.days, selectedDay: $viewModel.selectedDay)
                        sections
                        AttributionFooter()
                    }
                    .padding([.horizontal, .bottom])
                    .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { minY in
                        contentTop = minY
                    }
                }
                if isVoiceOverOn {
                    spokenBar
                        .accessibilitySortPriority(Constants.titlePriority)
                }
            }
            .background(.surface)
            .heroNavigationBar(title: "")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(Constants.title)
                        .font(.system(.headline, design: .rounded))
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityHidden(isVoiceOverOn)
                        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                            titleFrame = frame
                        }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(Constants.settingsTitle, systemImage: Constants.settingsIcon, action: showSettings)
                        .labelStyle(.iconOnly)
                        .buttonStyle(.glass(.clear))
                        .buttonBorderShape(.circle)
                        .accessibilityHidden(isVoiceOverOn)
                        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                            settingsButtonFrame = frame
                        }
                }
                .sharedBackgroundVisibility(.hidden)
            }
            .sheet(isPresented: $isShowingSettings) {
                SettingsView(regions: viewModel.regions, countryCode: $viewModel.countryCode)
            }
            .navigationDestination(isPresented: $isShowingPick) {
                if let pick = viewModel.pick {
                    EpisodeDetailView(episode: pick.episode, show: pick.show, service: service)
                }
            }
            .foregroundTask(id: viewModel.request) {
                await viewModel.loadSchedule()
            }
        }
    }

    private var spokenBar: some View {
        ZStack(alignment: .topLeading) {
            SpokenBarItem(
                label: { _ in AttributedString(Constants.spokenTitle) },
                traits: .isHeader,
                itemFrame: titleFrame)
                .accessibilitySortPriority(Constants.titlePriority)
            SpokenBarItem(
                label: { _ in AttributedString(Constants.spokenSettingsTitle) },
                traits: .isButton,
                itemFrame: settingsButtonFrame,
                action: showSettings)
                .accessibilitySortPriority(Constants.settingsPriority)
            if let pick = viewModel.pick {
                SpokenBarItem(
                    title: pick.show.name,
                    label: { viewModel.spokenPick(in: $0) ?? AttributedString() },
                    traits: .isButton,
                    itemFrame: pickFrame,
                    action: showPick)
            }
        }
        .ignoresSafeArea()
    }

    /// The suggestion's picture, down to where the content starts.
    private var pickFrame: CGRect {
        headerFrame.divided(atDistance: max(0, contentTop - headerFrame.minY), from: .minYEdge).slice
    }

    private func showPick() {
        isShowingPick = viewModel.pick != nil
    }

    private func showSettings() {
        isShowingSettings = true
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
                    airTime: tonight.pickAirTime,
                    spokenDescription: viewModel.spokenPick(in:),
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
        case .failed(let failure):
            loadingError(failure)
        case .loaded(let tonight):
            if let failure = viewModel.failures[.streaming] {
                DetailSection(title: Constants.streamingTitle) {
                    loadingError(failure)
                }
            } else if !tonight.streaming.isEmpty {
                DetailSection(title: Constants.streamingTitle) {
                    ShowCarousel(
                        items: tonight.streaming,
                        show: \.show,
                        caption: viewModel.caption(for:),
                        spokenDetails: { $0.spokenDetails(in: $1) }
                    ) { entry in
                        EpisodeDetailView(episode: entry.episode, show: entry.show, service: service)
                    }
                }
            }
            if let failure = viewModel.failures[.tv] {
                DetailSection(title: viewModel.timelineTitle) {
                    loadingError(failure)
                }
            } else {
                TimelineSection(
                    title: viewModel.timelineTitle,
                    regionName: viewModel.region.name,
                    timeZone: tonight.timeZone,
                    timeZoneName: tonight.timeZoneName,
                    spokenTimeZoneName: tonight.spokenTimeZoneName(in: .current),
                    timeSlots: tonight.timeSlots)
            }
        }
    }

    private func loadingError(_ failure: LoadingFailure) -> some View {
        LoadingErrorView(failure: failure) {
            await viewModel.loadSchedule()
        }
    }
}

#Preview {
    TonightView(service: TVMazeAPIServiceImpl())
        .modelContainer(for: SavedShowModel.self, inMemory: true)
}
