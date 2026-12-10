//
//  EnvironmentValues+DataSession.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.12.2026.
//

import SwiftUI

extension EnvironmentValues {
    @Entry var dataSession: DataSession = URLSession.shared
}
