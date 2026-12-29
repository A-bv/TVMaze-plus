//
//  SpokenBarTitle.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 29.12.2026.
//

import SwiftUI

/// The system draws the title of the navigation bar, and VoiceOver would always read it in the app's language.
struct SpokenBarTitle: UIViewControllerRepresentable {
    let locale: Locale

    func makeUIViewController(context: Context) -> Controller { Controller() }

    func updateUIViewController(_ controller: Controller, context: Context) {
        controller.language = locale.identifier(.bcp47)
    }

    final class Controller: UIViewController {
        var language: String? {
            didSet { updateTitle() }
        }

        override func viewIsAppearing(_ animated: Bool) {
            super.viewIsAppearing(animated)
            updateTitle()
        }

        private func updateTitle() {
            var page: UIViewController = self
            while let parent = page.parent, !(parent is UINavigationController) { page = parent }
            page.navigationItem.accessibilityLanguage = language
        }
    }
}
