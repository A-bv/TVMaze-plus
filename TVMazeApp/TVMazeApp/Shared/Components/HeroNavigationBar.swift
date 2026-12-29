//
//  HeroNavigationBar.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import SwiftUI

struct HeroNavigationBar: ViewModifier {
    private enum Constants {
        static let barHeight: CGFloat = 120
        static let shadeHeight: CGFloat = 180
        static let shadeOpacity = 0.6
    }

    let title: String
    let showName: String?

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.isPresented) private var isPresented
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @State private var isPastHeader = false

    func body(content: Content) -> some View {
        content
            .overlayPreferenceValue(HeroPictureShownKey.self, alignment: .top) { isPictureShown in
                if !isPastHeader && verticalSizeClass != .compact {
                    shade.pictureShade(isShown: isPictureShown)
                }
            }
            .onScrollGeometryChange(for: Bool.self) { [heroHeight = HeroImage.height(in: verticalSizeClass)] geometry in
                geometry.contentOffset.y > heroHeight - Constants.barHeight
            } action: { _, isPast in
                isPastHeader = isPast
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.surface, for: .navigationBar)
            .toolbarBackgroundVisibility(isPastHeader ? .visible : .hidden, for: .navigationBar)
            .toolbarColorScheme(isPastHeader ? colorScheme : .dark, for: .navigationBar)
            .navigationBarBackButtonHidden()
            .background {
                if isPresented {
                    SwipeBack()
                    SpokenBarTitle(locale: String?.firstWithLanguage(title, showName)?.spokenLocale ?? .current)
                }
            }
            .toolbar {
                if isPresented {
                    ToolbarItem(placement: .topBarLeading) {
                        HeroBackButton(color: isPastHeader ? .primary : .white)
                    }
                    .sharedBackgroundVisibility(.hidden)
                    if !isPastHeader && verticalSizeClass == .compact {
                        // The header already shows the title, and the bar's one would cover its picture.
                        ToolbarItem(placement: .principal) {
                            Color.clear.accessibilityHidden(true)
                        }
                    }
                }
            }
            .scrollEdgeEffectHidden(!isPastHeader, for: .top)
    }

    /// Keeps the white title readable over a light picture.
    private var shade: some View {
        let color = Color.black.opacity(Constants.shadeOpacity)
        return LinearGradient(colors: [color, color, .clear], startPoint: .top, endPoint: .bottom)
            .frame(height: Constants.shadeHeight)
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)
    }
}

extension View {
    func heroNavigationBar(title: String, showName: String? = nil) -> some View {
        modifier(HeroNavigationBar(title: title, showName: showName))
    }
}
