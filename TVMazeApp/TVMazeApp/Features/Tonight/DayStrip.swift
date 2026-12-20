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
        static let spokenLabel = String(localized: "Date picker")
        static let spokenDayHint = String(localized: "Swipe left or right. Double-tap to confirm.")
    }

    let days: [Date]
    @Binding var selectedDay: Date

    var body: some View {
        SpokenGroup(
            label: Constants.spokenLabel,
            value: String(localized: "Selected date: \(spokenName(of: selectedDay))"),
            firstIndex: days.firstIndex(of: selectedDay) ?? 0
        ) { focusedDay, leave in
            ColumnsLayout(columnCounts: [max(days.count, 1)] + Constants.wrappedColumnCounts) {
                ForEach(days, id: \.self) { day in
                    dayToggle(for: day, onSelect: leave)
                        .spokenGroupElement(
                            days.firstIndex(of: day),
                            focus: focusedDay,
                            hint: selectedDay == day ? Constants.spokenDayHint : nil)
                }
            }
            .transformEnvironment(\.neumorphicMetrics) { metrics in
                metrics.cornerRadius = Constants.cornerRadius
            }
        }
    }

    private func dayToggle(for day: Date, onSelect: (() -> Void)?) -> some View {
        Toggle(isOn: Binding(
            get: { selectedDay == day },
            set: { _ in
                selectedDay = day
                onSelect?()
            }
        )) {
            VStack(spacing: Constants.textSpacing) {
                Text(weekdayName(of: day))
                    .font(.caption.weight(.semibold))
                    .textCase(.uppercase)
                    .kerning(Constants.weekdayKerning)
                    .foregroundStyle(.secondaryText)
                Text(day.formatted(.dateTime.day()))
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(selectedDay == day ? Color.accentColor : Color.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Constants.verticalPadding)
        }
        .toggleStyle(NeumorphicToggleStyle())
        .accessibilityLabel(spokenName(of: day))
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
