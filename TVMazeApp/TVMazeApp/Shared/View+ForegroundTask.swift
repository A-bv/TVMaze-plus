//
//  View+ForegroundTask.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 24.12.2026.
//

import SwiftUI

extension View {
    /// Like `task(id:)`, and also runs again each time the app comes back from the background.
    func foregroundTask(id: some Equatable, action: @escaping () async -> Void) -> some View {
        modifier(ForegroundTask(id: id, action: action))
    }
}

private struct ForegroundTask<ID: Equatable>: ViewModifier {
    private struct Trigger: Equatable {
        let id: ID
        let isInBackground: Bool
    }

    let id: ID
    let action: () async -> Void

    @Environment(\.scenePhase) private var scenePhase

    func body(content: Content) -> some View {
        let trigger = Trigger(id: id, isInBackground: scenePhase == .background)
        content.task(id: trigger) {
            guard !trigger.isInBackground else { return }
            await action()
        }
    }
}
