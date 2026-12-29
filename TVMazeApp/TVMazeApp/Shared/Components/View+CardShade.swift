//
//  View+CardShade.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 27.12.2026.
//

import SwiftUI

private enum CardShadeConstants {
    static let opacity = 0.85
    static let fadeHeight: CGFloat = 48
}

extension View {
    /// Darkens the picture behind a card's white text, so it stays readable over a light one.
    func cardShade(isShown: Bool) -> some View {
        let shade = Color.black.opacity(CardShadeConstants.opacity)
        return frame(maxWidth: .infinity, alignment: .leading)
            .background {
                VStack(spacing: 0) {
                    LinearGradient(colors: [.clear, shade], startPoint: .top, endPoint: .bottom)
                        .frame(height: CardShadeConstants.fadeHeight)
                    shade
                }
                .padding(.top, -CardShadeConstants.fadeHeight)
                .pictureShade(isShown: isShown)
            }
    }
}
