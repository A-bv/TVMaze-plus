//
//  View+ScrollingMessage.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 28.12.2026.
//

import SwiftUI

extension View {
    /// Centers a message, and lets it scroll when the text is too large for the screen.
    func scrollingMessage() -> some View {
        ScrollView {
            self.padding(.vertical)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
    }
}
