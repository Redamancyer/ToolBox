import AppKit
import SwiftUI

final class MenuBarManager: NSObject, NSMenuDelegate {
    private var statusItem: NSStatusItem?
    private let appState: AppState
    private var scrollWindow: NSWindow?
    private var audioWindow: NSWindow?
    private var launchItem: NSMenuItem?

    init(appState: AppState) {
        self.appState = appState
        super.init()
    }

    func setup() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem?.button {
            let config = NSImage.SymbolConfiguration(pointSize: 14, weight: .regular)
            button.image = NSImage(systemSymbolName: "gearshape", accessibilityDescription: "ToolBox")?.withSymbolConfiguration(config)
        }
        statusItem?.menu = buildMenu()
    }

    private func buildMenu() -> NSMenu {
        let menu = NSMenu()
        menu.delegate = self

        let scrollItem = NSMenuItem(title: "平滑滚动", action: #selector(openScrollSettings), keyEquivalent: "")
        scrollItem.target = self
        scrollItem.image = NSImage(systemSymbolName: "computermouse", accessibilityDescription: nil)
        menu.addItem(scrollItem)

        let audioItem = NSMenuItem(title: "音频播放", action: #selector(openAudioSettings), keyEquivalent: "")
        audioItem.target = self
        audioItem.image = NSImage(systemSymbolName: "speaker.wave.2", accessibilityDescription: nil)
        menu.addItem(audioItem)

        menu.addItem(.separator())

        launchItem = NSMenuItem(title: "自启动", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        launchItem?.target = self
        menu.addItem(launchItem!)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "退出", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        return menu
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        launchItem?.state = appState.launchAtLogin ? .on : .off
    }

    @objc private func toggleLaunchAtLogin() {
        appState.launchAtLogin.toggle()
    }

    @objc private func openScrollSettings() {
        showWindow(&scrollWindow, title: "平滑滚动", id: "scroll") {
            SmoothScrollView(appState: self.appState)
                .padding(20)
                .frame(width: 380, height: 180)
        }
    }

    @objc private func openAudioSettings() {
        showWindow(&audioWindow, title: "音频播放", id: "audio") {
            SilentAudioView(appState: self.appState)
                .padding(20)
                .frame(width: 380, height: 180)
        }
    }

    private func showWindow<V: View>(_ window: inout NSWindow?, title: String, id: String, content: () -> V) {
        if let existing = window, existing.isVisible {
            existing.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let hostingController = NSHostingController(rootView: content())
        let newWindow = NSWindow(contentViewController: hostingController)
        newWindow.title = title
        newWindow.identifier = NSUserInterfaceItemIdentifier(id)
        newWindow.styleMask = [.titled, .closable]
        newWindow.isReleasedWhenClosed = false
        newWindow.layoutIfNeeded()
        newWindow.center()

        newWindow.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        window = newWindow
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
