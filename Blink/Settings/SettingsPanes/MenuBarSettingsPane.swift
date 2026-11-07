//
//  MenuBarSettingsPane.swift
//  Blink
//
//  Created by Ben on 3/25/26.
//

import SwiftUI

struct MenuBarSettingsPane: View {
    @Environment(AppState.self) private var appState

    @State private var resetAllConfirmationPresented = false

    private var manager: MenuBarSettingsManager {
        appState.settingsManager.menuBarSettingsManager
    }

    var body: some View {
        @Bindable var manager = manager
        Form {
            Section("Preview") {
                PreviewSpaceIconLabel(appState: appState, style: manager.iconStyle)
                    .frame(maxWidth: .infinity, minHeight: 30)
            }

            Section("Style") {
                stylePicker
            }

            Section("Appearance") {
                appearanceSlider(
                    "Size",
                    value: $manager.iconSize,
                    in: 10...40,
                    step: 1,
                    default: MenuBarSettingsManager.defaultIconSize
                )
                appearanceSlider(
                    "Corner radius",
                    value: $manager.iconCornerRadius,
                    in: 0...20,
                    step: 1,
                    default: MenuBarSettingsManager.defaultIconCornerRadius
                )
                appearanceSlider(
                    "Spacing",
                    value: $manager.iconSpacing,
                    in: 0...10,
                    step: 0.5,
                    default: MenuBarSettingsManager.defaultIconSpacing
                )
            }

            Section {
                LabeledContent("Restore every menu bar setting to its default") {
                    Button("Reset All…") {
                        resetAllConfirmationPresented = true
                    }
                }
            }
        }
        .confirmationDialog(
            "Reset menu bar appearance to default?",
            isPresented: $resetAllConfirmationPresented
        ) {
            Button("Reset", role: .destructive) {
                manager.resetAll()
            }
        } message: {
            Text("This will replace every menu bar setting with its default.")
        }
    }

    @ViewBuilder
    private var stylePicker: some View {
        @Bindable var manager = manager
        Picker("Display", selection: $manager.iconStyle) {
            ForEach(MenuBarIconStyle.allCases, id: \.self) { style in
                HStack(spacing: 7) {
                    PreviewSpaceIconLabel(appState: appState, style: style)
                    Text(style.displayName)
                }
                .padding(.vertical, 5)
                .tag(style)
            }
        }
        .pickerStyle(.radioGroup)
    }

    private func appearanceSlider(
        _ title: LocalizedStringKey,
        value: Binding<Double>,
        in bounds: ClosedRange<Double>,
        step: Double,
        default defaultValue: Double
    ) -> some View {
        LabeledContent(title) {
            HStack {
                ResetButton(binding: value, default: defaultValue)
                BlinkSlider(
                    LocalizedStringKey(value.wrappedValue.formatted()),
                    value: value,
                    in: bounds,
                    step: step
                )
                .frame(width: SettingsLayout.sliderWidth, height: 20)
            }
        }
    }
}

#Preview {
    MenuBarSettingsPane()
}
