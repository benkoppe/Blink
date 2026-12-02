//
//  Permission.swift
//  Blink
//
//  Created by Ben on 3/29/26.
//

import AXSwift
import Cocoa

// MARK: - Permission

/// An object that encapsulates the behavior of checking for and requesting
/// a specific permission for the app.
@MainActor @Observable
class Permission: Identifiable {
    /// A boolean value that indicates whether the app has this permission.
    private(set) var hasPermission = false

    /// The title of the permission.
    let title: String
    /// What the app uses the permission for.
    let summary: String
    /// The SF Symbol representing the permission.
    let symbol: String
    /// A boolean value that indicates if the app can work without this permission.
    let isRequired: Bool

    /// The function that checks permissions.
    private let check: () -> Bool
    /// The function that asks the system for the permission.
    private let request: () -> Void

    /// Runs on a timer to check permissions.
    @ObservationIgnored private var timerTask: Task<Void, Never>?

    /// Creates a permission.
    ///
    /// - Parameters:
    ///   - title: The title of the permission.
    ///   - summary: What the app uses the permission for.
    ///   - symbol: The SF Symbol representing the permission.
    ///   - isRequired: A Boolean value that indicates if the app can work without this permission.
    ///   - check: A function that checks permissions.
    ///   - request: A function that asks the system for the permission.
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

    /// Sets up the internal timer Task for the permission.
    private func configureTimer() {
        timerTask?.cancel()

        timerTask = Task { [weak self] in
            while let self, !Task.isCancelled {
                self.hasPermission = self.check()
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
        }
    }

    /// Asks the system for the permission, which shows its own prompt.
    func performRequest() {
        request()
    }

    /// Asynchronously waits for the app to be granted this permission.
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

    /// Stops running the permission check.
    func stopCheck() {
        timerTask?.cancel()
        timerTask = nil
    }
}

// MARK - AccessibilityPermission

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
