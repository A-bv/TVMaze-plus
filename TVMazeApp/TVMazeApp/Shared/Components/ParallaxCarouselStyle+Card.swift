//
//  ParallaxCarouselStyle+Card.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 19.12.2026.
//

import ParallaxKit
import SwiftUI

extension ParallaxCarouselStyle {
    static var card: ParallaxCarouselStyle {
        ParallaxCarouselStyle(cardWidthInset: 90, cornerRadius: 24, parallaxDistance: 50)
    }
}
