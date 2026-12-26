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
    private let collapse = ListCollapse(limit: Constants.collapsedCount)

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.rowSpacing) {
            Text(airTime)
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(Color.accentColor)
                .accessibilityAddTraits(.isHeader)
            ForEach(collapse.visible(timeSlot.entries)) { entry in
                NavigationLink {
                    EpisodeDetailView(episode: entry.episode, show: entry.show, service: service)
                } label: {
                    ScheduleRow(entry: entry)
                }
                .buttonStyle(.plain)
                .accessibilityInputLabels([entry.show.name])
            }
            if collapse.applies(to: timeSlot.entries) {
                if !collapse.isExpanded {
                    peek
                }
                ShowAllButton(count: timeSlot.entries.count, isExpanded: collapse.$isExpanded.animation())
            }
        }
    }

    private var airTime: String {
        timeSlot.time.formatted(Date.FormatStyle(date: .omitted, time: .shortened, timeZone: timeZone))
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
