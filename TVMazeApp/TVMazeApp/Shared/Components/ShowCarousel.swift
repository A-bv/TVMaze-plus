//
//  ShowCarousel.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import ParallaxKit
import SwiftUI

struct ShowCarousel<Item: Identifiable, Destination: View>: View {
    private enum Constants {
        static var height: CGFloat { 200 }
        static var horizontalBleed: CGFloat { -16 }
        static var textSpacing: CGFloat { 2 }
        static var shadeOpacity: Double { 0.8 }
    }

    let items: [Item]
    let show: (Item) -> ShowItemModel
    let caption: (Item) -> String
    let spokenDetails: (Item, Locale) -> AttributedString
    @ViewBuilder let destination: (Item) -> Destination

    @Environment(\.accessibilityReduceMotion) private var reducesMotion
    @ScaledMetric(relativeTo: .headline) private var height = Constants.height

    var body: some View {
        ParallaxCarousel(items, style: .card(reducesMotion: reducesMotion)) { item in
            PosterView(url: show(item).largePosterURL)
        } overlay: { item in
            NavigationLink {
                destination(item)
            } label: {
                VStack(alignment: .leading, spacing: Constants.textSpacing) {
                    Text(show(item).name)
                        .font(.headline)
                    Text(caption(item))
                        .font(.caption)
                }
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                .background {
                    LinearGradient(
                        colors: [.clear, .black.opacity(Constants.shadeOpacity)],
                        startPoint: .center,
                        endPoint: .bottom)
                }
                .contentShape(.rect)
                .spokenTitle(show(item).name) { spokenDetails(item, $0) }
            }
            .buttonStyle(.plain)
            .accessibilityInputLabels([show(item).name])
        }
        .frame(height: height)
        .padding(.horizontal, Constants.horizontalBleed)
    }
}
