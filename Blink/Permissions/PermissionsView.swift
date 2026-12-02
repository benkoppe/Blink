//
//  PermissionsView.swift
//  Blink
//
//  Created by Ben on 3/29/26.
//

import SwiftUI

struct PermissionsView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.openWindow) private var openWindow

    private var permissionsManager: PermissionsManager {
        appState.permissionsManager
    }

    private var isLimitedMode: Bool {
        permissionsManager.permissionsState == .hasRequiredPermissions
    }

    var body: some View {
        VStack(spacing: 0) {
            iconStack
                .padding(.top, 36)

            Text("Manage Permissions")
                .font(.system(size: 28, weight: .bold))
                .padding(.top, 14)

            Text("Grant access, then turn on \(Constants.appName) in System Settings.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.top, 6)

            permissionsCard
                .padding(.top, 22)

            Label(
                "\(Constants.appName) never collects or stores personal information.",
                systemImage: "lock.shield"
            )
            .font(.callout)
            .foregroundStyle(.secondary)
            .padding(.top, 14)

            continueButton
                .padding(.top, 20)
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 24)
        .frame(width: 480)
        .fixedSize(horizontal: false, vertical: true)
        .overlay(alignment: .topLeading) {
            quitButton
                .padding(14)
        }
        .readWindow { window in
            guard let window else { return }
            configure(window)
        }
    }

    // MARK: Header

    private var iconStack: some View {
        ZStack {
            if let settingsIcon = Self.systemSettingsIcon {
                Image(nsImage: settingsIcon)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 84, height: 84)
                    .opacity(0.7)
                    .offset(x: -34, y: -4)
            }

            AppIconImage()
                .frame(width: 96, height: 96)
                .offset(x: 26, y: 4)
                .shadow(color: .black.opacity(0.25), radius: 6, y: 3)
        }
        .frame(height: 104)
    }

    private static var systemSettingsIcon: NSImage? {
        NSWorkspace.shared
            .urlForApplication(withBundleIdentifier: "com.apple.systempreferences")
            .map { NSWorkspace.shared.icon(forFile: $0.path) }
    }

    // MARK: Permissions

    private var permissionsCard: some View {
        VStack(spacing: 0) {
            ForEach(permissionsManager.allPermissions) { permission in
                if permission.id != permissionsManager.allPermissions.first?.id {
                    Divider()
                        .padding(.horizontal, 14)
                }
                permissionRow(permission)
            }
        }
        .background(.quinary, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(.quaternary)
        }
    }

    private func permissionRow(_ permission: Permission) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: permission.symbol)
                .font(.system(size: 18))
                .foregroundStyle(.secondary)
                .frame(width: 34, height: 34)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(permission.title)
                    .font(.headline)
                Text(permission.summary)
                    .foregroundStyle(.secondary)
                if !permission.isRequired {
                    Text("Optional — \(Constants.appName) works in a limited mode without it.")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 12)

            permissionStatus(permission)
        }
        .padding(14)
    }

    @ViewBuilder
    private func permissionStatus(_ permission: Permission) -> some View {
        if permission.hasPermission {
            Label("Granted", systemImage: "checkmark.circle")
                .font(.callout.weight(.medium))
                .foregroundStyle(.green)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(.green.opacity(0.15), in: Capsule())
        } else {
            Button("Grant…") {
                grant(permission)
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private func grant(_ permission: Permission) {
        permission.performRequest()
        Task {
            await permission.waitForPermission()
            appState.activate(withPolicy: .regular)
            openWindow(id: Constants.permissionsWindowID)
        }
    }

    // MARK: Actions

    private var quitButton: some View {
        Button {
            quit()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.secondary)
                .frame(width: 24, height: 24)
                .background(.quaternary, in: Circle())
        }
        .buttonStyle(.plain)
        .focusable(false)
        .help("Quit \(Constants.appName)")
    }

    private var continueButton: some View {
        Button {
            appState.performSetup()
            appState.permissionsWindow?.close()
            appState.appDelegate?.openSettingsWindow()
        } label: {
            Text(isLimitedMode ? "Continue in Limited Mode" : "Continue")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .disabled(permissionsManager.permissionsState == .missingPermissions)
    }

    // MARK: Window

    private func configure(_ window: NSWindow) {
        window.styleMask.remove([.closable, .miniaturizable])
        for button in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] {
            window.standardWindowButton(button)?.isHidden = true
        }
        window.isMovableByWindowBackground = true

        // Extend the content under the hidden title bar.
        if let contentView = window.contentView {
            with(contentView.safeAreaInsets) { insets in
                insets.bottom = -insets.bottom
                insets.left = -insets.left
                insets.right = -insets.right
                insets.top = -insets.top
                contentView.additionalSafeAreaInsets = insets
            }
        }
    }
}

#Preview {
    PermissionsView()
}
