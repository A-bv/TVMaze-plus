//
//  ListCollapse.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 26.12.2026.
//

import SwiftUI

/// Shortens a long list until someone asks for all of it. VoiceOver goes through the whole list, with no button to look for.
struct ListCollapse: DynamicProperty {
    @State var isExpanded = false
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn
    private let limit: Int

    init(limit: Int) {
        self.limit = limit
    }

    func applies<Item>(to items: [Item]) -> Bool {
        !isVoiceOverOn && items.count > limit
    }

    func visible<Item>(_ items: [Item]) -> [Item] {
        applies(to: items) && !isExpanded ? Array(items.prefix(limit)) : items
    }
}
