//
//  SettingsSliderRow.swift
//  Blink
//

import SwiftUI

struct SettingsSliderRow<Label: View>: View {
    private static var sliderWidth: CGFloat { 220 }

    @Binding private var value: Double
    private let bounds: ClosedRange<Double>
    private let step: Double
    private let defaultValue: Double
    private let label: Label

    init(
        value: Binding<Double>,
        in bounds: ClosedRange<Double>,
        step: Double,
        default defaultValue: Double,
        @ViewBuilder label: () -> Label
    ) {
        self._value = value
        self.bounds = bounds
        self.step = step
        self.defaultValue = defaultValue
        self.label = label()
    }

    var body: some View {
        LabeledContent {
            HStack {
                ResetButton(binding: $value, default: defaultValue)
                BlinkSlider(
                    LocalizedStringKey(value.formatted()),
                    value: $value,
                    in: bounds,
                    step: step
                )
                .frame(width: Self.sliderWidth, height: 20)
            }
        } label: {
            label
        }
    }
}
