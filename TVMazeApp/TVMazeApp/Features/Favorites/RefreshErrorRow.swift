//
//  RefreshErrorRow.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 24.12.2026.
//

import NeumorphicSwiftUI
import SwiftUI

struct RefreshErrorRow: View {
    private enum Constants {
        static let message = String(localized: "Some shows couldn't be updated.")
        static let retryTitle = String(localized: "Try again")
        static let spacing: CGFloat = 12
    }

    let retry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            Text(Constants.message)
                .font(.subheadline)
                .foregroundStyle(.secondaryText)
            Button(Constants.retryTitle, action: retry)
                .font(.subheadline.weight(.semibold))
                .buttonStyle(NeumorphicButtonStyle())
        }
        .onAppear {
            AccessibilityNotification.Announcement(Constants.message).post()
        }
    }
}
