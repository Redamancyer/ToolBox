import Foundation
import Observation
import ServiceManagement

@Observable
final class AppState {
    var onScrollSettingsChanged: (() -> Void)?

    private var isLoading = false

    var launchAtLogin: Bool = false {
        didSet {
            guard !isLoading else { return }
            saveSingle("launchAtLogin", value: launchAtLogin)
            updateLoginItem()
        }
    }

    var smoothScrollEnabled: Bool = false {
        didSet { guard !isLoading else { return }; save(); onScrollSettingsChanged?() }
    }
    var smoothness: Double = 0.7 {
        didSet { guard !isLoading else { return }; save(); onScrollSettingsChanged?() }
    }
    var speed: Double = 4.0 {
        didSet { guard !isLoading else { return }; save(); onScrollSettingsChanged?() }
    }

    var accessibilityGranted: Bool = false {
        didSet { onScrollSettingsChanged?() }
    }

    var animationDurationSeconds: Double {
        0.05 + smoothness * 0.45
    }

    var pixelMultiplier: Double {
        speed
    }

    init() {
        load()
        syncLoginItemStatus()
    }

    private func save() {
        let d = UserDefaults.standard
        d.set(smoothScrollEnabled, forKey: "smoothScrollEnabled")
        d.set(smoothness, forKey: "smoothness")
        d.set(speed, forKey: "speed")
    }

    private func saveSingle(_ key: String, value: Any) {
        UserDefaults.standard.set(value, forKey: key)
    }

    private func load() {
        isLoading = true
        defer { isLoading = false }

        let d = UserDefaults.standard
        if d.object(forKey: "smoothScrollEnabled") != nil {
            smoothScrollEnabled = d.bool(forKey: "smoothScrollEnabled")
        }
        if d.object(forKey: "smoothness") != nil {
            smoothness = d.double(forKey: "smoothness")
        }
        if d.object(forKey: "speed") != nil {
            speed = d.double(forKey: "speed")
        }
        if d.object(forKey: "launchAtLogin") != nil {
            launchAtLogin = d.bool(forKey: "launchAtLogin")
        }
    }

    private func updateLoginItem() {
        let service = SMAppService.mainApp
        do {
            if launchAtLogin {
                try service.register()
            } else {
                try service.unregister()
            }
        } catch {
            print("Failed to update login item: \(error)")
        }
    }

    private func syncLoginItemStatus() {
        let status = SMAppService.mainApp.status
        let registered = (status == .enabled)
        if registered != launchAtLogin {
            isLoading = true
            launchAtLogin = registered
            isLoading = false
            saveSingle("launchAtLogin", value: launchAtLogin)
        }
    }
}
