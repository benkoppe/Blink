//
//  SettingsNavigation.swift
//  Blink
//

import SwiftUI

enum SettingsPane: String, CaseIterable, Identifiable {
    case general = "General"
    case gestures = "Gestures"
    case hotkeys = "Hotkeys"
    case menuBar = "Menu Bar"
    case about = "About"

    var id: Self { self }

    var title: LocalizedStringKey { LocalizedStringKey(rawValue) }

    static let sidebarGroups: [[SettingsPane]] = [[.gestures, .hotkeys], [.menuBar], [.about]]

    /// `nil` for General, whose sidebar row shows the app icon.
    var iconTile: SettingsIconTile? {
        switch self {
        case .general: nil
        case .gestures: SettingsIconTile(symbol: "hand.draw.fill", tint: .orange)
        case .hotkeys: SettingsIconTile(symbol: "command", tint: .gray)
        case .menuBar: SettingsIconTile(symbol: "menubar.rectangle", tint: .blue)
        case .about: SettingsIconTile(symbol: Constants.sfSymbol, tint: .purple)
        }
    }
}

struct SettingsNavigationHistory {
    private(set) var current: SettingsPane = .general
    private var backStack: [SettingsPane] = []
    private var forwardStack: [SettingsPane] = []

    var canGoBack: Bool { !backStack.isEmpty }
    var canGoForward: Bool { !forwardStack.isEmpty }

    mutating func navigate(to pane: SettingsPane) {
        guard pane != current else { return }
        backStack.append(current)
        forwardStack.removeAll()
        current = pane
    }

    mutating func goBack() {
        guard let previous = backStack.popLast() else { return }
        forwardStack.append(current)
        current = previous
    }

    mutating func goForward() {
        guard let next = forwardStack.popLast() else { return }
        backStack.append(current)
        current = next
    }
}
