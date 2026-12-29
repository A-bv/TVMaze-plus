//
//  Answer.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 29.12.2026.
//

nonisolated struct Answer<Model: Sendable>: Sendable {
    let model: Model
    /// Saved earlier, and read because the network or the server failed.
    let isCached: Bool
}
