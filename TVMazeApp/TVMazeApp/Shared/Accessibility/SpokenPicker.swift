//
//  SpokenPicker.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 25.12.2026.
//

import SwiftUI

/// What VoiceOver reads in place of a picker: one button, which a double tap opens.
/// Swiping left or right then changes the option, nothing else on screen can be reached, and a double tap confirms.
///
/// UIKit, because VoiceOver then has to see other elements than the ones on screen, which SwiftUI can't do.
struct SpokenPicker: UIViewRepresentable {
    let instructions: String
    let options: [String]
    let selectedIndex: Int
    /// The option VoiceOver is on, while the picker is open.
    @Binding var adjustedIndex: Int?
    let label: (_ option: String) -> String
    let onConfirm: (Int) -> Void

    func makeUIView(context: Context) -> SpokenPickerButton {
        SpokenPickerButton(picker: self)
    }

    func updateUIView(_ button: SpokenPickerButton, context: Context) {
        button.update(picker: self)
    }
}

final class SpokenPickerButton: UIView {
    private enum Constants {
        static let focusDelay = Duration.milliseconds(500)
    }

    private var picker: SpokenPicker
    fileprivate private(set) var index: Int
    fileprivate private(set) var readsInstructions = false
    /// Every option while the picker is open. All there from the start, as VoiceOver misses one added later.
    private var options: [SpokenPickerOption] = []
    private weak var heldWindow: UIWindow?

    init(picker: SpokenPicker) {
        self.picker = picker
        index = picker.selectedIndex
        super.init(frame: .zero)
        isAccessibilityElement = true
        accessibilityTraits = .button
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var accessibilityLabel: String? {
        get { picker.label(picker.options[index]) }
        set {}
    }

    override func accessibilityActivate() -> Bool {
        open()
        return true
    }

    override func willMove(toWindow newWindow: UIWindow?) {
        super.willMove(toWindow: newWindow)
        if newWindow == nil { close() }
    }

    func update(picker: SpokenPicker) {
        self.picker = picker
        if options.isEmpty { index = picker.selectedIndex }
    }

    fileprivate func label(at index: Int) -> String {
        readsInstructions && index == self.index ? picker.instructions : picker.options[index]
    }

    private func open() {
        guard let window, options.isEmpty else { return }
        readsInstructions = true
        options = picker.options.indices.map { SpokenPickerOption(index: $0, button: self, window: window) }
        window.accessibilityElements = options
        heldWindow = window
        UIAccessibility.post(notification: .layoutChanged, argument: options[index])
    }

    private func close() {
        guard !options.isEmpty else { return }
        heldWindow?.accessibilityElements = nil
        options = []
        picker.adjustedIndex = nil
    }

    fileprivate func confirm() {
        close()
        picker.onConfirm(index)
        UIAccessibility.post(notification: .screenChanged, argument: self)
    }

    fileprivate func didFocus(on newIndex: Int) {
        guard !options.isEmpty, newIndex != index else { return }
        readsInstructions = false
        index = newIndex
        picker.adjustedIndex = newIndex
    }

    /// Touching elsewhere can still take VoiceOver away: it comes back.
    fileprivate func didLoseFocus() {
        Task {
            // Going from one option to the next leaves both for a moment.
            try? await Task.sleep(for: Constants.focusDelay)
            guard !options.isEmpty, !options.contains(where: { $0.accessibilityElementIsFocused() }) else { return }
            UIAccessibility.post(notification: .layoutChanged, argument: options[index])
        }
    }
}

private final class SpokenPickerOption: UIAccessibilityElement {
    private enum Constants {
        static let endWidth: CGFloat = 24
    }

    private let index: Int
    private weak var button: SpokenPickerButton?

    init(index: Int, button: SpokenPickerButton, window: UIWindow) {
        self.index = index
        self.button = button
        super.init(accessibilityContainer: window)
    }

    override var accessibilityLabel: String? {
        get { button?.label(at: index) }
        set {}
    }

    /// The whole picker, so the cursor stays still. The other options only take its ends,
    /// so a finger in the middle doesn't change the option.
    override var accessibilityFrame: CGRect {
        get {
            guard let button else { return .zero }
            let frame = UIAccessibility.convertToScreenCoordinates(button.bounds, in: button)
            guard index != button.index else { return frame }
            return frame.divided(atDistance: Constants.endWidth, from: index < button.index ? .minXEdge : .maxXEdge).slice
        }
        set {}
    }

    override func accessibilityElementDidBecomeFocused() {
        super.accessibilityElementDidBecomeFocused()
        button?.didFocus(on: index)
    }

    override func accessibilityElementDidLoseFocus() {
        super.accessibilityElementDidLoseFocus()
        button?.didLoseFocus()
    }

    override func accessibilityActivate() -> Bool {
        button?.confirm()
        return true
    }

    /// Only a double tap closes the picker.
    override func accessibilityPerformEscape() -> Bool {
        true
    }
}
