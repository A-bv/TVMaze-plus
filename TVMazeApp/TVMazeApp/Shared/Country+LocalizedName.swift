//
//  Country+LocalizedName.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 19.12.2026.
//

import Foundation

extension Country {
    func localizedName(in locale: Locale = .current) -> String {
        locale.localizedString(forRegionCode: code) ?? name
    }
}
