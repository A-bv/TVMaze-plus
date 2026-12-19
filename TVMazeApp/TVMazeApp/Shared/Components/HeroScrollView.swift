//
//  HeroScrollView.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 11.12.2026.
//

import ParallaxKit
import SwiftUI

/// A stretchy hero image whose height grows when its title needs more room, so large text sizes never cut it.
struct HeroScrollView<Overlay: View, Content: View>: View {
    private enum Constants {
        static var navigationBarClearance: CGFloat { 60 }
        static var contentTopPadding: CGFloat { 34 }
        static var parallaxIntensity: CGFloat { 0.5 }
    }

    let imageURL: URL?
    var placeholderIcon: String?
    var contentTopPadding = Constants.contentTopPadding
    @ViewBuilder let overlay: (_ scrollOffset: CGFloat) -> Overlay
    @ViewBuilder let content: () -> Content

    @Environment(\.accessibilityReduceMotion) private var reducesMotion
    @State private var overlayHeight: CGFloat = 0

    var body: some View {
        StretchyHeaderScrollView(
            headerHeight: max(HeroImage.height, overlayHeight + Constants.navigationBarClearance),
            cardColor: .surface,
            contentTopPadding: contentTopPadding,
            parallaxIntensity: reducesMotion ? 0 : Constants.parallaxIntensity
        ) {
            if let placeholderIcon {
                HeroImage(url: imageURL, placeholderIcon: placeholderIcon)
            } else {
                HeroImage(url: imageURL)
            }
        } headerOverlay: { scrollOffset in
            overlay(scrollOffset)
                .fixedSize(horizontal: false, vertical: true)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
                    overlayHeight = height
                }
        } content: {
            content()
        }
    }
}
