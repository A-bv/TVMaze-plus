//
//  TimeSlotView.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import SwiftUI

struct TimeSlotView: View {
    private enum Constants {
        static let collapsedCount = 3
        static let rowSpacing: CGFloat = 14
        static let peekHeight: CGFloat = 40
    }

    let timeSlot: TimeSlotItemModel
    let timeZone: TimeZone

    @Environment(\.tvMazeService) private var service
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.rowSpacing) {
            Text(airTime)
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(Color.accentColor)
                .accessibilityAddTraits(.isHeader)
            ForEach(visibleEntries) { entry in
                NavigationLink {
                    EpisodeDetailView(episode: entry.episode, show: entry.show, service: service)
                } label: {
                    ScheduleRow(entry: entry)
                }
                .buttonStyle(.plain)
                .accessibilityInputLabels([entry.show.name])
            }
            if isCollapsible {
                if !isExpanded {
                    peek
                }
                ShowAllButton(count: timeSlot.entries.count, isExpanded: $isExpanded.animation())
            }
        }
    }

    private var airTime: String {
        timeSlot.time.formatted(Date.FormatStyle(date: .omitted, time: .shortened, timeZone: timeZone))
    }

    /// VoiceOver goes through every program, with no button to look for.
    private var isCollapsible: Bool {
        !isVoiceOverOn && timeSlot.entries.count > Constants.collapsedCount
    }

    private var visibleEntries: [ScheduleItemModel] {
        isCollapsible && !isExpanded ? Array(timeSlot.entries.prefix(Constants.collapsedCount)) : timeSlot.entries
    }

    private var peek: some View {
        ScheduleRow(entry: timeSlot.entries[Constants.collapsedCount])
            .frame(height: Constants.peekHeight, alignment: .top)
            .clipped()
            .mask {
                LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
            }
            .accessibilityHidden(true)
    }
}
