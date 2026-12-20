//
//  StatTileRow.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 11.12.2026.
//

import SwiftUI

/// Lays stat tiles side by side, and stacks them at accessibility text sizes so their values stay whole.
struct StatTileRow<Content: View>: View {
    private enum Constants {
        static var spacing: CGFloat { 14 }
    }

    @ViewBuilder let content: () -> Content

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Constants.spacing))
            : AnyLayout(HStackLayout(spacing: Constants.spacing))
        layout {
            content()
        }
        // Gives every tile the height of the tallest one.
        .fixedSize(horizontal: false, vertical: true)
    }
}
