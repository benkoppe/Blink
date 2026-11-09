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

    /// Sidebar groups, rendered with a gap between each.
    static let sidebarGroups: [[SettingsPane]] = [[.gestures, .hotkeys], [.menuBar], [.about]]

    var symbol: String {
        switch self {
        case .general: "gearshape.fill"
        case .gestures: "hand.draw.fill"
        case .hotkeys: "command"
        case .menuBar: "menubar.rectangle"
        case .about: Constants.sfSymbol
        }
    }

    var tint: Color {
        switch self {
        case .general: .gray
        case .gestures: .orange
        case .hotkeys: .gray
        case .menuBar: .blue
        case .about: .purple
        }
    }
}

/// Browser-style back/forward history for the settings window.
struct SettingsNavigationHistory {
    private(set) var current: SettingsPane
    private var backStack: [SettingsPane] = []
    private var forwardStack: [SettingsPane] = []

    init(initial: SettingsPane = .general) {
        current = initial
    }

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
