//
//  Permission.swift
//  Blink
//
//  Created by Ben on 3/29/26.
//

import AXSwift
import Cocoa

@MainActor @Observable
class Permission: Identifiable {
    private(set) var hasPermission = false

    let title: String
    let summary: String
    let symbol: String
    let isRequired: Bool

    private let check: () -> Bool
    private let request: () -> Void

    @ObservationIgnored private var timerTask: Task<Void, Never>?

    init(
        title: String,
        summary: String,
        symbol: String,
        isRequired: Bool,
        check: @escaping () -> Bool,
        request: @escaping () -> Void
    ) {
        self.title = title
        self.summary = summary
        self.symbol = symbol
        self.isRequired = isRequired
        self.check = check
        self.request = request
        self.hasPermission = check()
        configureTimer()
    }

    private func configureTimer() {
        timerTask?.cancel()

        timerTask = Task { [weak self] in
            while let self, !Task.isCancelled {
                self.hasPermission = self.check()
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
        }
    }

    /// Shows the system prompt, which also adds the app to the System Settings list.
    func performRequest() {
        request()
    }

    func waitForPermission() async {
        configureTimer()

        guard !hasPermission else { return }

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            Task { @MainActor in
                var resumed = false

                func observe() {
                    withObservationTracking {
                        _ = MainActor.assumeIsolated { self.hasPermission }
                    } onChange: {
                        Task { @MainActor in
                            guard !resumed else { return }

                            if self.hasPermission {
                                resumed = true
                                continuation.resume()
                            } else {
                                observe()  // re-arm
                            }
                        }
                    }
                }

                observe()
            }
        }
    }

    func stopCheck() {
        timerTask?.cancel()
        timerTask = nil
    }
}

final class AccessibilityPermission: Permission {
    init() {
        super.init(
            title: "Accessibility",
            summary: "Lets \(Constants.appName) switch spaces instantly and read your trackpad gestures.",
            symbol: "accessibility",
            isRequired: true,
            check: {
                checkIsProcessTrusted()
            },
            request: {
                checkIsProcessTrusted(prompt: true)
            }
        )
    }
}
