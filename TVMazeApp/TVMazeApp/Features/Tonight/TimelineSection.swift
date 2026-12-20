//
//  TimelineSection.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import SwiftUI

struct TimelineSection: View {
    private enum Constants {
        static let separator = " · "
        static let emptyMessage = String(localized: "No evening listings on this day.")
    }

    let title: String
    let regionName: String
    let timeZone: TimeZone
    let timeZoneName: String
    let spokenTimeZoneName: String
    let timeSlots: [TimeSlotItemModel]

    var body: some View {
        DetailSection(
            title: title,
            subtitle: regionName + Constants.separator + timeZoneName,
            spokenTitle: "\(title). \(regionName), \(spokenTimeZoneName)"
        ) {
            if timeSlots.isEmpty {
                Text(Constants.emptyMessage)
                    .foregroundStyle(.secondaryText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical)
            }
            ForEach(timeSlots) { timeSlot in
                if timeSlot.id != timeSlots.first?.id {
                    Divider()
                }
                TimeSlotView(timeSlot: timeSlot, timeZone: timeZone)
            }
        }
    }
}
