//
//  AboutSettingsPane.swift
//  Blink
//
//  Created by Ben on 3/25/26.
//

import SwiftUI

struct AboutSettingsPane: View {
    @Environment(AppState.self) private var appState

    private var updatesManager: UpdatesManager {
        appState.updatesManager
    }

    private var lastUpdateCheckString: String {
        if let date = updatesManager.lastUpdateCheckDate {
            date.formatted(date: .abbreviated, time: .standard)
        } else {
            "Never"
        }
    }

    var body: some View {
        @Bindable var updatesManager = updatesManager
        Form {
            Section {
                appInfo
            }

            Section("Updates") {
                Toggle(
                    "Automatically check for updates",
                    isOn: $updatesManager.automaticallyChecksForUpdates
                )
                Toggle(
                    "Automatically download updates",
                    isOn: $updatesManager.automaticallyDownloadsUpdates
                )
                if updatesManager.canCheckForUpdates {
                    LabeledContent {
                        Button("Check for Updates") {
                            updatesManager.checkForUpdates()
                        }
                    } label: {
                        Text("Last checked")
                        Text(lastUpdateCheckString)
                    }
                }
            }

            Section {
                LabeledContent("Stop all gestures and hotkeys and close \(Constants.appName)") {
                    Button("Quit \(Constants.appName)") {
                        quit()
                    }
                }
            }
        }
    }

    private var appInfo: some View {
        HStack(spacing: 16) {
            AppIconImage()
                .frame(width: 72, height: 72)

            VStack(alignment: .leading, spacing: 2) {
                Text(Constants.appName)
                    .font(.system(size: 28, weight: .semibold))
                Text("Version \(Constants.versionString)")
                    .foregroundStyle(.secondary)
                Text(Constants.copyrightString)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
}
