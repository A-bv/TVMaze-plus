//
//  ParallaxCarouselStyle+Card.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 19.12.2026.
//

import ParallaxKit
import SwiftUI

extension ParallaxCarouselStyle {
    static func card(in verticalSizeClass: UserInterfaceSizeClass?) -> ParallaxCarouselStyle {
        ParallaxCarouselStyle(cardWidthInset: cardWidthInset(in: verticalSizeClass), cornerRadius: 24, parallaxDistance: 50)
    }

    /// Cards stay about as wide in landscape as in portrait, so their pictures aren't cut to a strip.
    static func cardWidthInset(in verticalSizeClass: UserInterfaceSizeClass?) -> CGFloat {
        verticalSizeClass == .compact ? 440 : 90
    }
}
