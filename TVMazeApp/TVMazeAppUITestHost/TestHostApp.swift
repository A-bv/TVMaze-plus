//
//  TestHostApp.swift
//  TVMazeAppUITestHost
//
//  Created by Alexandre Bevilacqua on 18.11.2026.
//

import SwiftData
import SwiftUI

@main
struct TestHostApp: App {
    private let session = FakeDataSession()

    init() {
        UIView.setAnimationsEnabled(false)
        UserDefaults.standard.removeObject(forKey: "countryCode")
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .softCinemaTheme()
                .environment(\.tvMazeService, TVMazeAPIServiceImpl(session: session))
                .environment(\.dataSession, session)
        }
        .modelContainer(for: SavedShowModel.self, inMemory: true)
    }
}
