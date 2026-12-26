//
//  View+SpokenToggle.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 19.12.2026.
//

import SwiftUI

extension View {
    /// Makes VoiceOver present a toggle as a plain button, without its on/off state.
    func spokenAsButton() -> some View {
        accessibilityRemoveTraits(.isToggle)
            .accessibilityValue("")
    }

    /// Makes VoiceOver present a toggle as one choice among several, selected or not.
    func spokenAsChoice(isSelected: Bool) -> some View {
        spokenAsButton()
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
