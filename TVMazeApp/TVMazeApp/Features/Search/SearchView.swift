//
//  SearchView.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 26.09.2026.
//

import NeumorphicSwiftUI
import SwiftData
import SwiftUI

struct SearchView: View {
    private enum Constants {
        static let title = String(localized: "Search")
        static let showsPrompt = String(localized: "Search a show")
        static let peoplePrompt = String(localized: "Search a person")
        static let spokenFieldShortcut = String(localized: "Go to the search field")
        static let showsScope = String(localized: "Shows")
        static let peopleScope = String(localized: "People")
        static let emptyTitle = String(localized: "Search for a show")
        static let emptyMessage = String(localized: "Type a show's name and press Search.")
        static let emptyIcon = "tv"
        static let emptyPeopleTitle = String(localized: "Search for a person")
        static let emptyPeopleMessage = String(localized: "Type a person's name and press Search.")
        static let emptyPeopleIcon = "person"
        static let rowSpacing: CGFloat = 14
        static let favoritePadding: CGFloat = 12
        static let fieldShortcutHeight: CGFloat = 16
    }

    @Environment(\.tvMazeService) private var service
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn
    @State private var viewModel: SearchViewModel
    @State private var searchText = ""
    @State private var submittedSearch = ""
    @State private var submitCount = 0
    @State private var scope = SearchViewModel.SearchScope.shows
    @FocusState private var isFieldFocused: Bool

    init(service: TVMazeAPIService) {
        _viewModel = State(initialValue: SearchViewModel(service: service))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text(Constants.title)
                    .font(.largeTitle.weight(.bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding([.horizontal, .top])
                    .accessibilityAddTraits(.isHeader)
                scopePicker
                    .overlay(alignment: .bottom) {
                        if isVoiceOverOn { fieldShortcut }
                    }
                content
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .background(.surface)
            .navigationTitle(Constants.title)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .searchable(text: $searchText, prompt: scope == .shows ? Constants.showsPrompt : Constants.peoplePrompt)
            .searchFocused($isFieldFocused)
            .onSubmit(of: .search) {
                submittedSearch = searchText
                submitCount += 1
            }
            .onChange(of: searchText) {
                if searchText.isEmpty {
                    submittedSearch = ""
                }
            }
            .onChange(of: viewModel.state) {
                if let announcement = viewModel.announcement {
                    AccessibilityNotification.Announcement(announcement).post()
                }
            }
            .task(id: SearchQuery(entry: submittedSearch, scope: scope, submitCount: submitCount)) {
                await viewModel.search(entry: submittedSearch, scope: scope)
            }
        }
    }

    private var scopePicker: some View {
        AdaptiveRow {
            ForEach(SearchViewModel.SearchScope.allCases, id: \.self) { option in
                Toggle(isOn: Binding(
                    get: { scope == option },
                    set: { _ in scope = option }
                )) {
                    Text(option == .shows ? Constants.showsScope : Constants.peopleScope)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(scope == option ? Color.accentColor : Color.primary)
                        .frame(maxWidth: .infinity)
                }
                .toggleStyle(NeumorphicToggleStyle())
                .spokenAsChoice(isSelected: scope == option)
            }
        }
        .padding()
    }

    /// iOS places the search field after the results and the tab bar, a long way for VoiceOver.
    private var fieldShortcut: some View {
        Button {
            isFieldFocused = true
        } label: {
            Color.clear
                .contentShape(.rect)
        }
        .frame(height: Constants.fieldShortcutHeight)
        .accessibilityLabel(Constants.spokenFieldShortcut)
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle where scope == .people:
            ContentUnavailableView(
                Constants.emptyPeopleTitle,
                systemImage: Constants.emptyPeopleIcon,
                description: Text(Constants.emptyPeopleMessage).foregroundStyle(.secondaryText))
                .scrollingMessage()
        case .idle:
            ContentUnavailableView(
                Constants.emptyTitle,
                systemImage: Constants.emptyIcon,
                description: Text(Constants.emptyMessage).foregroundStyle(.secondaryText))
                .scrollingMessage()
        case .failed(let failure):
            LoadingErrorView(failure: failure) {
                submitCount += 1
            }
            .scrollingMessage()
        case .loading:
            LoadingIndicator()
        case .loaded(let shows, let entry) where shows.isEmpty:
            ContentUnavailableView.search(text: entry)
                .foregroundStyle(.primary, .secondaryText)
                .scrollingMessage()
        case .loaded(let shows, _):
            ScrollView {
                LazyVStack(spacing: Constants.rowSpacing) {
                    ForEach(shows) { show in
                        NavigationLink {
                            ShowDetailView(show: show, service: service)
                        } label: {
                            ShowRow(show: show)
                        }
                        .buttonStyle(NeumorphicButtonStyle())
                        .accessibilityInputLabels([show.name])
                        .overlay(alignment: .trailing) {
                            FavoriteButton(show: show)
                                .padding(.trailing, Constants.favoritePadding)
                        }
                    }
                }
                .padding()
            }
        case .loadedPeople(let people, let entry) where people.isEmpty:
            ContentUnavailableView.search(text: entry)
                .foregroundStyle(.primary, .secondaryText)
                .scrollingMessage()
        case .loadedPeople(let people, _):
            ScrollView {
                LazyVStack(spacing: Constants.rowSpacing) {
                    ForEach(people) { person in
                        NavigationLink {
                            PersonDetailView(person: person, service: service)
                        } label: {
                            PersonRow(person: person)
                        }
                        .buttonStyle(NeumorphicButtonStyle())
                    }
                }
                .padding()
            }
        }
    }
}

private struct SearchQuery: Equatable {
    let entry: String
    let scope: SearchViewModel.SearchScope
    let submitCount: Int
}

#Preview {
    SearchView(service: TVMazeAPIServiceImpl())
        .modelContainer(for: SavedShowModel.self, inMemory: true)
}
