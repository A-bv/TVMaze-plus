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
    }

    let imageURL: URL?
    let previewURL: URL?
    var placeholderIcon: String?
    var contentTopPadding = Constants.contentTopPadding
    @ViewBuilder let overlay: (_ scrollOffset: CGFloat) -> Overlay
    @ViewBuilder let content: () -> Content

    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @State private var overlayHeight: CGFloat = 0
    @State private var shownURLs: Set<URL> = []

    private var isPictureShown: Bool { imageURL.map(shownURLs.contains) ?? false }

    var body: some View {
        GeometryReader { geometry in
            let sideInset = max(geometry.safeAreaInsets.leading, geometry.safeAreaInsets.trailing)

            StretchyHeaderScrollView(
                headerHeight: max(HeroImage.height(in: verticalSizeClass), overlayHeight + Constants.navigationBarClearance),
                cardColor: .surface,
                contentTopPadding: contentTopPadding
            ) {
                Group {
                    if let placeholderIcon {
                        HeroImage(url: imageURL, previewURL: previewURL, shownURLs: $shownURLs, placeholderIcon: placeholderIcon)
                    } else {
                        HeroImage(url: imageURL, previewURL: previewURL, shownURLs: $shownURLs)
                    }
                }
                .environment(\.heroSideInset, sideInset)
            } headerOverlay: { scrollOffset in
                overlay(scrollOffset)
                    .environment(\.heroSideInset, sideInset)
                    .fixedSize(horizontal: false, vertical: true)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
                        overlayHeight = height
                    }
            } content: {
                content()
                    .padding(.horizontal, sideInset)
            }
            // The picture reaches both edges in landscape, but what is read stays clear of the camera.
            .ignoresSafeArea(edges: .horizontal)
            .environment(\.isHeroPictureShown, isPictureShown)
            .preference(key: HeroPictureShownKey.self, value: isPictureShown)
        }
    }
}
