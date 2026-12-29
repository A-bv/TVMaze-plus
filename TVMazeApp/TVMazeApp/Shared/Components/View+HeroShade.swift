//
//  View+HeroShade.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import SwiftUI

struct HeroShade: ViewModifier {
    /// The room kept beside the title for the whole picture.
    static let landscapePictureWidth: CGFloat = 300

    private enum Constants {
        static let topPadding: CGFloat = 120
        static let landscapeTopPadding: CGFloat = 40
        static let landscapeTrailingPadding: CGFloat = 80
        static let opacity = 0.6
    }

    @Environment(\.heroSideInset) private var sideInset
    @Environment(\.isHeroPictureShown) private var isPictureShown
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var isLandscape: Bool { verticalSizeClass == .compact }

    func body(content: Content) -> some View {
        let shade = Color.black.opacity(Constants.opacity)
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.trailing, isLandscape && !dynamicTypeSize.isAccessibilitySize ? Self.landscapePictureWidth + Constants.landscapeTrailingPadding : 0)
            .padding(.top, isLandscape ? Constants.landscapeTopPadding : Constants.topPadding)
            .padding(.horizontal, sideInset)
            .background {
                // In landscape, the blurred picture is already dark enough.
                if !isLandscape {
                    VStack(spacing: 0) {
                        LinearGradient(colors: [.clear, shade], startPoint: .top, endPoint: .bottom)
                            .frame(height: Constants.topPadding)
                        shade
                    }
                    .pictureShade(isShown: isPictureShown)
                }
            }
    }
}

extension EnvironmentValues {
    /// Keeps what the header shows clear of the camera in landscape.
    @Entry var heroSideInset: CGFloat = 0
    @Entry var isHeroPictureShown = false
}

/// Tells the navigation bar, which is outside the header, that the header's picture is on screen.
struct HeroPictureShownKey: PreferenceKey {
    static let defaultValue = false

    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

extension View {
    func heroShade() -> some View {
        modifier(HeroShade())
    }
}
