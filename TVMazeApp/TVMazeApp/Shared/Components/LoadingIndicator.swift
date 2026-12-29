//
//  LoadingIndicator.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 29.12.2026.
//

import SwiftUI

struct LoadingIndicator: View {
    var body: some View {
        ProgressView()
            .accessibilityLabel(String(localized: "Loading"))
    }
}
