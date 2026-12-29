//
//  HeroImage.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import SwiftUI

struct HeroImage: View {
    /// Shorter in landscape, so the content below it stays in sight.
    static func height(in verticalSizeClass: UserInterfaceSizeClass?) -> CGFloat {
        verticalSizeClass == .compact ? 240 : 460
    }

    private enum Constants {
        static let shadeOpacity = 0.8
        static let placeholderIcon = "tv"
        static let landscapeShadeOpacity = 0.6
        static let landscapeBlurRadius: CGFloat = 30
        static let landscapePictureTopPadding: CGFloat = 12
        static let landscapePictureHeight: CGFloat = 168
        /// Leaves room for the button in the corner.
        static let landscapePictureTrailingPadding: CGFloat = 64
    }

    let url: URL?
    var previewURL: URL?
    @Binding var shownURLs: Set<URL>
    var placeholderIcon = Constants.placeholderIcon

    @Environment(\.heroSideInset) private var sideInset
    @Environment(\.isHeroPictureShown) private var isPictureShown
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    var body: some View {
        if verticalSizeClass == .compact {
            landscapePicture
        } else {
            PosterView(url: url, previewURL: previewURL, placeholderIcon: placeholderIcon, shownURLs: $shownURLs)
                .overlay {
                    LinearGradient(
                        colors: [.clear, .black.opacity(Constants.shadeOpacity)],
                        startPoint: .center,
                        endPoint: .bottom)
                        .pictureShade(isShown: isPictureShown)
                }
        }
    }

    /// A tall poster would lose most of itself in a wide header: it is shown whole, over a blurred copy.
    private var landscapePicture: some View {
        PosterView(url: url, previewURL: previewURL, placeholderIcon: placeholderIcon, shownURLs: $shownURLs)
            .blur(radius: url == nil ? 0 : Constants.landscapeBlurRadius, opaque: true)
            .clipped()
            .overlay {
                Color.black.opacity(Constants.landscapeShadeOpacity)
                    .pictureShade(isShown: isPictureShown)
            }
            .overlay(alignment: .topTrailing) {
                if !dynamicTypeSize.isAccessibilitySize {
                    PosterView(url: url, previewURL: previewURL, showsWholePicture: true)
                        .frame(width: HeroShade.landscapePictureWidth, height: Constants.landscapePictureHeight)
                        .padding(.top, Constants.landscapePictureTopPadding)
                        .padding(.trailing, sideInset + Constants.landscapePictureTrailingPadding)
                }
            }
    }
}
