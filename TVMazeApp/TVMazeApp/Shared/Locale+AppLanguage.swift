//
//  Locale+AppLanguage.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 20.12.2026.
//

import Foundation

extension Locale {
    var isAppLanguage: Bool {
        language.languageCode == Locale.current.language.languageCode
    }
}
