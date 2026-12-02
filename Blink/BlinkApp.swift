//
//  BlinkApp.swift
//  Blink
//
//  Created by Ben on 3/23/26.
//

import SwiftUI

@main
struct BlinkApp: App {
    @NSApplicationDelegateAdaptor var appDelegate: AppDelegate

    private var appState: AppState {
        appDelegate.appState
    }

    var body: some Scene {
        Window(Constants.settingsWindowTitle, id: Constants.settingsWindowID) {
            SettingsView()
                .readWindow { window in
                    guard let window else { return }
                    appState.assignSettingsWindow(window)
                }
                .frame(minWidth: 700, minHeight: 440)
        }
        .commandsRemoved()
        .windowResizability(.contentSize)
        .defaultSize(width: 760, height: 540)
        .environment(appState)

        PermissionsWindow(appState: appState)
    }
}

@MainActor
func quit() {
    NSApplication.shared.terminate(nil)
}
