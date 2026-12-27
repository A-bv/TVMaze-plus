//
//  DayStrip.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import NeumorphicSwiftUI
import SwiftUI

struct DayStrip: View {
    private enum Constants {
        static let textSpacing: CGFloat = 4
        static let verticalPadding: CGFloat = 8
        static let cornerRadius: CGFloat = 12
        static let weekdayKerning: CGFloat = 0.5
        static let wrappedColumnCounts = [4, 3]
    }

    let days: [Date]
    @Binding var selectedDay: Date

    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn
    @State private var adjustedIndex: Int?

    var body: some View {
        ColumnsLayout(columnCounts: [max(days.count, 1)] + Constants.wrappedColumnCounts) {
            ForEach(days, id: \.self) { day in
                dayToggle(for: day)
            }
        }
        .transformEnvironment(\.neumorphicMetrics) { metrics in
            metrics.cornerRadius = Constants.cornerRadius
        }
        .accessibilityHidden(isVoiceOverOn)
        .overlay {
            if isVoiceOverOn { spokenPicker }
        }
    }

    private var spokenPicker: some View {
        VStack {
            SpokenPicker(
                instructions: String(localized: "Swipe left or right to adjust. Double-tap to confirm."),
                options: days.map(spokenName(of:)),
                selectedIndex: days.firstIndex(of: selectedDay) ?? 0,
                adjustedIndex: $adjustedIndex,
                label: { String(localized: "Selected date: \($0)") },
                onConfirm: { selectedDay = days[$0] })
        }
        .accessibilityElement(children: .contain)
    }

    /// The chosen day, or the one VoiceOver is on while it changes the date.
    private var shownDay: Date {
        adjustedIndex.map { days[$0] } ?? selectedDay
    }

    private func dayToggle(for day: Date) -> some View {
        Toggle(isOn: Binding(
            get: { shownDay == day },
            set: { _ in selectedDay = day }
        )) {
            VStack(spacing: Constants.textSpacing) {
                Text(weekdayName(of: day))
                    .font(.caption.weight(.semibold))
                    .textCase(.uppercase)
                    .kerning(Constants.weekdayKerning)
                    .foregroundStyle(.secondaryText)
                Text(day.formatted(.dateTime.day()))
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(shownDay == day ? Color.accentColor : Color.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Constants.verticalPadding)
        }
        .toggleStyle(NeumorphicToggleStyle())
        .accessibilityLabel(spokenName(of: day))
        .accessibilityInputLabels([spokenName(of: day), "\(weekdayName(of: day)) \(day.formatted(.dateTime.day()))"])
        .spokenAsChoice(isSelected: selectedDay == day)
    }

    private func spokenName(of day: Date) -> String {
        day.formatted(.dateTime.weekday(.wide).day().month(.wide))
    }

    /// The abbreviated weekday without its trailing period (French "sam." becomes "sam"), so it takes less room.
    private func weekdayName(of day: Date) -> String {
        day.formatted(.dateTime.weekday(.abbreviated)).trimmingCharacters(in: .punctuationCharacters)
    }
}

/// Places views in rows of equal-width columns, using the first column count where every view fits on one line,
/// and keeping every view in place when the column count changes.
private struct ColumnsLayout: Layout {
    let columnCounts: [Int]

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let idealWidth = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        guard let width = proposal.width else {
            let columns = columnCounts.first ?? 1
            return CGSize(width: idealWidth * CGFloat(columns), height: height(columns: columns, cellWidth: idealWidth, subviews: subviews))
        }
        let columns = columnCount(for: width, subviews: subviews)
        return CGSize(width: width, height: height(columns: columns, cellWidth: width / CGFloat(columns), subviews: subviews))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let columns = columnCount(for: bounds.width, subviews: subviews)
        let cellWidth = bounds.width / CGFloat(columns)
        var y = bounds.minY
        for (row, height) in rowHeights(columns: columns, cellWidth: cellWidth, subviews: subviews).enumerated() {
            for column in 0..<columns {
                let index = row * columns + column
                guard index < subviews.count else { break }
                subviews[index].place(
                    at: CGPoint(x: bounds.minX + cellWidth * CGFloat(column), y: y),
                    proposal: ProposedViewSize(width: cellWidth, height: height))
            }
            y += height
        }
    }

    private func columnCount(for width: CGFloat, subviews: Subviews) -> Int {
        let idealWidth = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        return columnCounts.first { width / CGFloat($0) >= idealWidth } ?? columnCounts.last ?? 1
    }

    private func height(columns: Int, cellWidth: CGFloat, subviews: Subviews) -> CGFloat {
        rowHeights(columns: columns, cellWidth: cellWidth, subviews: subviews).reduce(0, +)
    }

    private func rowHeights(columns: Int, cellWidth: CGFloat, subviews: Subviews) -> [CGFloat] {
        stride(from: 0, to: subviews.count, by: columns).map { start in
            subviews[start..<min(start + columns, subviews.count)]
                .map { $0.sizeThatFits(ProposedViewSize(width: cellWidth, height: nil)).height }
                .max() ?? 0
        }
    }
}
