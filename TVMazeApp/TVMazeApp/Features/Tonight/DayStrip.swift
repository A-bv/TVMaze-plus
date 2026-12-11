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
        static let largeTextColumns = 4
        static let accessibilityTextColumns = 3
    }

    let days: [Date]
    @Binding var selectedDay: Date

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ColumnsLayout(columns: columnCount) {
            ForEach(days, id: \.self) { day in
                dayToggle(for: day)
            }
        }
        .transformEnvironment(\.neumorphicMetrics) { metrics in
            metrics.cornerRadius = Constants.cornerRadius
        }
    }

    /// One row of days at standard sizes, then fewer columns as the text grows so weekday names stay whole.
    private var columnCount: Int {
        switch dynamicTypeSize {
        case ...DynamicTypeSize.xLarge: max(days.count, 1)
        case ...DynamicTypeSize.accessibility3: Constants.largeTextColumns
        default: Constants.accessibilityTextColumns
        }
    }

    private func dayToggle(for day: Date) -> some View {
        Toggle(isOn: Binding(
            get: { selectedDay == day },
            set: { _ in selectedDay = day }
        )) {
            VStack(spacing: Constants.textSpacing) {
                Text(day.formatted(.dateTime.weekday(.abbreviated)))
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
        .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
    }
}

/// Places views in rows of equal-width columns, keeping every view in place when the column count changes.
private struct ColumnsLayout: Layout {
    let columns: Int

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let cellWidth = cellWidth(for: proposal.width, subviews: subviews)
        let height = rowHeights(cellWidth: cellWidth, subviews: subviews).reduce(0, +)
        return CGSize(width: cellWidth * CGFloat(columns), height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let cellWidth = bounds.width / CGFloat(columns)
        let heights = rowHeights(cellWidth: cellWidth, subviews: subviews)
        var y = bounds.minY
        for (row, height) in heights.enumerated() {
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

    private func cellWidth(for width: CGFloat?, subviews: Subviews) -> CGFloat {
        if let width {
            return width / CGFloat(columns)
        }
        return subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
    }

    private func rowHeights(cellWidth: CGFloat, subviews: Subviews) -> [CGFloat] {
        stride(from: 0, to: subviews.count, by: columns).map { start in
            subviews[start..<min(start + columns, subviews.count)]
                .map { $0.sizeThatFits(ProposedViewSize(width: cellWidth, height: nil)).height }
                .max() ?? 0
        }
    }
}
