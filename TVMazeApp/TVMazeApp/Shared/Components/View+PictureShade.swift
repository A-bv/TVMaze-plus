//
//  View+PictureShade.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 29.12.2026.
//

import SwiftUI

extension Animation {
    static let pictureFade = Animation.easeOut(duration: 0.4)
}

extension View {
    /// Fades a shade in together with the picture it darkens.
    func pictureShade(isShown: Bool) -> some View {
        opacity(isShown ? 1 : 0)
            .animation(.pictureFade, value: isShown)
    }
}
