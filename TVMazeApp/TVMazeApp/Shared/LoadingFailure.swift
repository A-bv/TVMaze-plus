//
//  LoadingFailure.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 24.12.2026.
//

import Foundation

enum LoadingFailure: Equatable {
    case connection
    case service

    init(_ error: Error) {
        self = error is URLError ? .connection : .service
    }

    var message: String {
        switch self {
        case .connection: String(localized: "Check your internet connection.")
        case .service: String(localized: "TVmaze can't answer right now.")
        }
    }
}
