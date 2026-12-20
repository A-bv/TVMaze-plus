//
//  SpokenGroup.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 20.12.2026.
//

import SwiftUI

/// Makes VoiceOver present several elements as a single one, which a double tap enters.
/// Swiping left or right then goes through the elements, and moving on to anything else closes the group.
struct SpokenGroup<Content: View>: View {
    typealias Focus = AccessibilityFocusState<Int?>.Binding

    private enum Constants {
        static var focusDelay: Duration { .milliseconds(300) }
    }

    private enum Phase {
        case outside, moving, inside
    }

    let label: String
    var value = ""
    var firstIndex = 0
    @ViewBuilder let content: (_ focus: Focus, _ leave: (() -> Void)?) -> Content

    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn
    @State private var phase = Phase.outside
    @AccessibilityFocusState private var focusedIndex: Int?
    @AccessibilityFocusState private var isSummaryFocused: Bool

    var body: some View {
        VStack {
            content($focusedIndex, leaveAction)
                .accessibilityHidden(isVoiceOverOn && phase == .outside)
        }
        .overlay {
            if isVoiceOverOn && phase != .inside { summary }
        }
        .accessibilityElement(children: .contain)
        .accessibilityAction(.escape, leave)
        .onChange(of: focusedIndex) { closeIfVoiceOverLeft() }
    }

    private var summary: some View {
        Button(action: enter) {
            Color.clear
                .contentShape(.rect)
        }
        .accessibilityLabel(label)
        .accessibilityValue(value)
        .accessibilityFocused($isSummaryFocused)
    }

    private var leaveAction: (() -> Void)? {
        guard isVoiceOverOn, phase != .outside else { return nil }
        return leave
    }

    private func enter() {
        move(to: .inside) { focusedIndex = firstIndex }
    }

    private func leave() {
        move(to: .outside) { isSummaryFocused = true }
    }

    private func closeIfVoiceOverLeft() {
        guard phase == .inside, focusedIndex == nil else { return }
        Task {
            // Going from one element to the next can clear the focus for a moment.
            try? await Task.sleep(for: Constants.focusDelay)
            if phase == .inside, focusedIndex == nil { phase = .outside }
        }
    }

    /// Keeps both sides reachable until VoiceOver has moved, or it would lose its place and start from the app's name.
    private func move(to newPhase: Phase, focus: @escaping () -> Void) {
        phase = .moving
        Task {
            try? await Task.sleep(for: Constants.focusDelay)
            focus()
            try? await Task.sleep(for: Constants.focusDelay)
            phase = newPhase
        }
    }
}

private struct SpokenGroupElement: ViewModifier {
    let index: Int?
    let focus: AccessibilityFocusState<Int?>.Binding
    let hint: String?

    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn

    func body(content: Content) -> some View {
        content
            .accessibilityRemoveTraits(isVoiceOverOn ? [.isButton, .isSelected] : [])
            .accessibilityHint(hint ?? "", isEnabled: hint != nil)
            .accessibilityFocused(focus, equals: index)
    }
}

extension View {
    /// An element of a group: VoiceOver reads its name alone, and how to use the group on the element with a hint.
    func spokenGroupElement(_ index: Int?, focus: AccessibilityFocusState<Int?>.Binding, hint: String?) -> some View {
        modifier(SpokenGroupElement(index: index, focus: focus, hint: hint))
    }
}
