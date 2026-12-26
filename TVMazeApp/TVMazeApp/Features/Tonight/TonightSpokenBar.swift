//
//  TonightSpokenBar.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 26.12.2026.
//

import SwiftUI

/// Where the top of the Guide is on screen, so VoiceOver outlines what it reads.
struct TonightFrames {
    var title = CGRect.zero
    var settingsButton = CGRect.zero
    var header = CGRect.zero
    var contentTop: CGFloat = 0

    /// The suggestion's picture, down to where the content starts.
    var pick: CGRect {
        header.divided(atDistance: max(0, contentTop - header.minY), from: .minYEdge).slice
    }
}

/// What VoiceOver reads at the top of the Guide, in this order: the title, the settings and the suggestion.
struct TonightSpokenBar: View {
    private enum Constants {
        static let settingsTitle = String(localized: "App settings")
        static let titlePriority = 2.0
        static let settingsPriority = 1.0
    }

    let title: String
    let pick: ScheduleItemModel?
    let spokenPick: (Locale) -> AttributedString?
    let frames: TonightFrames
    let showSettings: () -> Void
    let showPick: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            SpokenBarItem(
                label: { _ in AttributedString(String(localized: "\(title) screen")) },
                traits: .isHeader,
                itemFrame: frames.title)
                .accessibilitySortPriority(Constants.titlePriority)
            SpokenBarItem(
                label: { _ in AttributedString(Constants.settingsTitle) },
                traits: .isButton,
                itemFrame: frames.settingsButton,
                action: showSettings)
                .accessibilitySortPriority(Constants.settingsPriority)
            if let pick {
                SpokenBarItem(
                    title: pick.show.name,
                    label: { spokenPick($0) ?? AttributedString() },
                    traits: .isButton,
                    itemFrame: frames.pick,
                    action: showPick)
            }
        }
        .ignoresSafeArea()
    }
}
