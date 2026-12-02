//
//  SettingsView.swift
//  Blink
//
//  Created by Ben on 3/25/26.
//

import SwiftUI

struct SettingsView: View {
    @Environment(AppState.self) private var appState

    @State private var history = SettingsNavigationHistory()

    private var bindingsEnabled: Bool {
        appState.settingsManager.generalSettingsManager.bindingsEnabled
    }

    private var selection: Binding<SettingsPane?> {
        Binding(
            get: { history.current },
            set: { pane in
                if let pane { history.navigate(to: pane) }
            }
        )
    }

    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            detailView
                .formStyle(.grouped)
                .navigationTitle(history.current.title)
                .toolbar { navigationButtons }
        }
    }

    private var sidebar: some View {
        List(selection: selection) {
            Section {
                generalRow
            }

            ForEach(Array(SettingsPane.sidebarGroups.enumerated()), id: \.offset) { _, group in
                Section {
                    ForEach(group) { pane in
                        sidebarRow(for: pane)
                    }
                }
            }
        }
        .removeSidebarToggle()
        .navigationSplitViewColumnWidth(min: 200, ideal: 220, max: 260)
    }

    private var generalRow: some View {
        HStack(spacing: 10) {
            AppIconImage()
                .frame(width: 32, height: 32)
            VStack(alignment: .leading, spacing: 0) {
                Text(SettingsPane.general.title)
                    .font(.headline)
                Text(bindingsEnabled ? "Active" : "Paused")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .tag(SettingsPane.general)
    }

    private func sidebarRow(for pane: SettingsPane) -> some View {
        Label {
            Text(pane.title)
        } icon: {
            pane.iconTile
        }
        .tag(pane)
    }

    @ToolbarContentBuilder
    private var navigationButtons: some ToolbarContent {
        ToolbarItemGroup(placement: .navigation) {
            Button("Back", systemImage: "chevron.left") {
                history.goBack()
            }
            .disabled(!history.canGoBack)
            .keyboardShortcut("[", modifiers: .command)

            Button("Forward", systemImage: "chevron.right") {
                history.goForward()
            }
            .disabled(!history.canGoForward)
            .keyboardShortcut("]", modifiers: .command)
        }
    }

    @ViewBuilder
    private var detailView: some View {
        switch history.current {
        case .general:
            GeneralSettingsPane()
        case .gestures:
            GestureSettingsPane()
        case .hotkeys:
            HotkeysSettingsPane()
        case .menuBar:
            MenuBarSettingsPane()
        case .about:
            AboutSettingsPane()
        }
    }
}

#Preview {
    SettingsView()
}
