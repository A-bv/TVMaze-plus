//
//  String+Rating.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 29.12.2026.
//

import Foundation

extension String {
    /// A rating as a language writes it: "7.7" becomes "7,7" in French.
    func ratingText(in locale: Locale = .current) -> String {
        Double(self)?.formatted(.number.precision(.fractionLength(1)).locale(locale)) ?? self
    }
}
