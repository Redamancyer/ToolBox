import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    let appState = AppState()
    private var menuBarManager: MenuBarManager?
    private let scrollInterceptor = ScrollInterceptor()

    func applicationDidFinishLaunching(_ notification: Notification) {
        checkAccessibility()

        menuBarManager = MenuBarManager(appState: appState)
        menuBarManager?.setup()

        appState.onScrollSettingsChanged = { [weak self] in
            DispatchQueue.main.async { self?.applyScrollState() }
        }

        applyScrollState()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    private func checkAccessibility() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
        appState.accessibilityGranted = AXIsProcessTrustedWithOptions(options)
        if !appState.accessibilityGranted {
            pollAccessibility()
        }
    }

    private func pollAccessibility() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self else { return }
            if AXIsProcessTrusted() {
                self.appState.accessibilityGranted = true
            } else {
                self.pollAccessibility()
            }
        }
    }

    private func applyScrollState() {
        scrollInterceptor.animator.durationSeconds = appState.animationDurationSeconds
        scrollInterceptor.animator.pixelMultiplier = appState.pixelMultiplier
        if appState.smoothScrollEnabled && appState.accessibilityGranted {
            scrollInterceptor.start()
        } else {
            scrollInterceptor.stop()
        }
    }
}
