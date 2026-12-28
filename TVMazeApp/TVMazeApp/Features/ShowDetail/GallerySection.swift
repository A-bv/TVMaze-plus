//
//  GallerySection.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import ParallaxKit
import SwiftUI

struct GallerySection: View {
    private enum Constants {
        static let title = String(localized: "Gallery")
        static let height: CGFloat = 210
        static let horizontalBleed: CGFloat = -16
        static let parallaxDistance: CGFloat = 100
    }

    let gallery: [GalleryItemModel]

    @Environment(\.verticalSizeClass) private var verticalSizeClass

    var body: some View {
        DetailSection(title: Constants.title) {
            ParallaxCarousel(
                gallery,
                style: ParallaxCarouselStyle(
                    cardWidthInset: ParallaxCarouselStyle.cardWidthInset(in: verticalSizeClass),
                    parallaxDistance: Constants.parallaxDistance)
            ) { item in
                PosterView(url: item.url)
            }
            .scrollClipDisabled()
            .frame(height: Constants.height)
            .padding(.horizontal, Constants.horizontalBleed)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(gallery.count) images")
            .accessibilityAddTraits(.isImage)
        }
    }
}
