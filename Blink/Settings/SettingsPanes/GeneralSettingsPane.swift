//
//  GeneralSettingsPane.swift
//  Blink
//
//  Created by Ben on 3/25/26.
//

import LaunchAtLogin
import SwiftUI

struct GeneralSettingsPane: View {
    @Environment(AppState.self) private var appState

    private var manager: GeneralSettingsManager {
        appState.settingsManager.generalSettingsManager
    }

    private var instantGestureSpeedPresetBinding: Binding<InstantGestureSpeedPreset> {
        Binding(
            get: { manager.instantGestureSpeed.preset },
            set: { newValue in
                var setting = manager.instantGestureSpeed
                setting.preset = newValue
                manager.instantGestureSpeed = setting
            }
        )
    }

    private var instantGestureCustomValueBinding: Binding<Double> {
        Binding(
            get: { manager.instantGestureSpeed.customValue },
            set: { newValue in
                var setting = manager.instantGestureSpeed
                setting.customValue = max(1, newValue)
                manager.instantGestureSpeed = setting
            }
        )
    }

    var body: some View {
        Form {
            Section {
                status
                LaunchAtLogin.Toggle()
            }

            Section("Behavior") {
                wrapSpaceSwitching
                instantGestureSpeed
            }
        }
    }

    @ViewBuilder
    private var status: some View {
        LabeledContent {
            if manager.bindingsEnabled {
                Button("Pause \(Constants.appName)") {
                    manager.bindingsEnabled = false
                }
                .tint(.red)
            } else {
                Button("Resume \(Constants.appName)") {
                    manager.bindingsEnabled = true
                }
                .buttonStyle(.borderedProminent)
            }
        } label: {
            HStack(spacing: 12) {
                AppIconImage()
                    .frame(width: 40, height: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Text(Constants.appName)
                        .font(.headline)
                    Text(
                        manager.bindingsEnabled
                            ? "Active — gestures and hotkeys are on"
                            : "Paused — all gestures and hotkeys are disabled"
                    )
                    .foregroundStyle(.secondary)
                }
            }
        }
        .controlSize(.large)
    }

    @ViewBuilder
    private var wrapSpaceSwitching: some View {
        @Bindable var manager = manager
        Toggle(isOn: $manager.wrapSpaceSwitching) {
            Text("Wrap-around spaces")
            Text("Going left from Space 1 jumps to the last space, and vice versa")
        }
    }

    @ViewBuilder
    private var instantGestureSpeed: some View {
        LabeledContent {
            HStack {
                let presetVelocity = manager.instantGestureSpeed.preset.presetVelocity

                ResetButton(
                    binding: instantGestureSpeedPresetBinding,
                    default: .instant
                )

                TextField(
                    "Velocity",
                    value: presetVelocity.map { .constant($0) } ?? instantGestureCustomValueBinding,
                    format: .number.precision(.fractionLength(0...0))
                )
                .labelsHidden()
                .disabled(presetVelocity != nil)
                .textFieldStyle(.roundedBorder)
                .frame(width: 90)
                .multilineTextAlignment(.trailing)

                Picker("Speed", selection: instantGestureSpeedPresetBinding) {
                    ForEach(InstantGestureSpeedPreset.allCases, id: \.self) { preset in
                        Text(preset.displayName).tag(preset)
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
                .fixedSize()
            }
        } label: {
            Text("Instant switch speed")
            Text("Animation velocity for instant switching and multi-space jumps")
        }
    }
}

#Preview {
    GeneralSettingsPane()
}
