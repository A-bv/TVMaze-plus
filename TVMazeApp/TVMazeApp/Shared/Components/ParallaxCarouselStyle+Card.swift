//
//  ParallaxCarouselStyle+Card.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 19.12.2026.
//

import ParallaxKit
import SwiftUI

extension ParallaxCarouselStyle {
    static func card(reducesMotion: Bool) -> ParallaxCarouselStyle {
        ParallaxCarouselStyle(cardWidthInset: 90, cornerRadius: 24, parallaxDistance: reducesMotion ? 0 : 50)
    }
}
