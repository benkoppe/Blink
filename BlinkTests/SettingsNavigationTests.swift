import Testing

@testable import Blink

@Suite("Settings navigation")
struct SettingsNavigationTests {
    @Test("Back and forward walk the visited panes")
    func backAndForward() {
        var history = SettingsNavigationHistory()
        history.navigate(to: .gestures)
        history.navigate(to: .hotkeys)

        history.goBack()
        #expect(history.current == .gestures)
        history.goBack()
        #expect(history.current == .general)
        #expect(!history.canGoBack)

        history.goForward()
        #expect(history.current == .gestures)
        #expect(history.canGoForward)
    }

    @Test("Navigating after going back clears forward history")
    func navigateClearsForward() {
        var history = SettingsNavigationHistory()
        history.navigate(to: .gestures)
        history.goBack()
        history.navigate(to: .about)

        #expect(!history.canGoForward)
        history.goBack()
        #expect(history.current == .general)
    }

    @Test("Reselecting the current pane is not recorded")
    func reselectIsIgnored() {
        var history = SettingsNavigationHistory()
        history.navigate(to: .general)
        #expect(!history.canGoBack)
    }

    @Test("Search matches titles and keywords case-insensitively")
    func search() {
        #expect(SettingsPane.menuBar.matches("menu"))
        #expect(SettingsPane.gestures.matches("TRACKPAD"))
        #expect(!SettingsPane.about.matches("trackpad"))
        #expect(SettingsPane.about.matches("  "))
    }
}
