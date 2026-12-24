//
//  String+HTML.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import Foundation

extension String {
    private static let htmlEntities = [
        ("&quot;", "\""),
        ("&apos;", "'"),
        ("&nbsp;", " "),
        ("&lt;", "<"),
        ("&gt;", ">"),
        ("&amp;", "&")
    ]

    func strippingHTML() -> String {
        replacingOccurrences(of: "</p>\\s*<p[^>]*>", with: "\n\n", options: .regularExpression)
            .replacingOccurrences(of: "<br\\s*/?>", with: "\n", options: .regularExpression)
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .decodingHTMLEntities()
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func decodingHTMLEntities() -> String {
        let decodedNumbers = replacing(#/&#(\d+);/#) { match in
            UInt32(match.1).flatMap(Unicode.Scalar.init).map { String($0) } ?? String(match.0)
        }
        return Self.htmlEntities.reduce(decodedNumbers) { text, entity in
            text.replacingOccurrences(of: entity.0, with: entity.1)
        }
    }
}
