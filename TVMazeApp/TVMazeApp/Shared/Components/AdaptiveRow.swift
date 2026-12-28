//
//  AdaptiveRow.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 11.12.2026.
//

import SwiftUI

/// Lays views side by side, and stacks them at accessibility text sizes so their words stay whole.
struct AdaptiveRow<Content: View>: View {
    private enum Constants {
        static var spacing: CGFloat { 14 }
    }

    @ViewBuilder let content: () -> Content

    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize && verticalSizeClass != .compact
            ? AnyLayout(VStackLayout(spacing: Constants.spacing))
            : AnyLayout(HStackLayout(spacing: Constants.spacing))
        layout {
            content()
        }
        // Gives every view the height of the tallest one.
        .fixedSize(horizontal: false, vertical: true)
    }
}
