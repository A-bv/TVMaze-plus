//
//  LoadingErrorView.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import NeumorphicSwiftUI
import SwiftUI

struct LoadingErrorView: View {
    private enum Constants {
        static let title = String(localized: "Something went wrong")
        static let icon = "exclamationmark.triangle"
        static let retryTitle = String(localized: "Try again")
    }

    let failure: LoadingFailure
    let retry: () async -> Void

    var body: some View {
        ContentUnavailableView {
            Label(Constants.title, systemImage: Constants.icon)
        } description: {
            Text(failure.message)
                .foregroundStyle(.secondaryText)
        } actions: {
            Button(Constants.retryTitle) {
                Task { await retry() }
            }
            .buttonStyle(NeumorphicButtonStyle())
        }
        .onAppear {
            AccessibilityNotification.Announcement(Constants.title).post()
        }
    }
}
