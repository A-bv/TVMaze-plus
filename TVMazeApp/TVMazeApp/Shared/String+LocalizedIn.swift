//
//  String+LocalizedIn.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 20.12.2026.
//

import Foundation

extension String {
    /// Looks up a text in the given language, whatever the app's language.
    init(localized resource: LocalizedStringResource, in locale: Locale) {
        var resource = resource
        resource.locale = locale
        self.init(localized: resource)
    }
}
