//
//  SwipeBack.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 28.12.2026.
//

import SwiftUI

/// Hiding the system's back button also turns off the swipes that go back: this keeps them on while the page is shown.
struct SwipeBack: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Controller { Controller() }
    func updateUIViewController(_ controller: Controller, context: Context) {}

    final class Controller: UIViewController, UIGestureRecognizerDelegate {
        private var systemDelegates: [(gesture: UIGestureRecognizer, delegate: UIGestureRecognizerDelegate?)] = []

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            guard systemDelegates.isEmpty, let navigationController else { return }
            let gestures = [navigationController.interactivePopGestureRecognizer, navigationController.interactiveContentPopGestureRecognizer]
            systemDelegates = gestures.compactMap { $0 }.map { ($0, $0.delegate) }
            systemDelegates.forEach { $0.gesture.delegate = self }
        }

        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
            systemDelegates.forEach { $0.gesture.delegate = $0.delegate }
            systemDelegates = []
        }
    }
}
