import Foundation
import Observation
import ServiceManagement

@Observable
final class AppState {
    var onScrollSettingsChanged: (() -> Void)?
    var onAudioSettingsChanged: (() -> Void)?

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

    var silentAudioEnabled: Bool = false {
        didSet { guard !isLoading else { return }; save(); onAudioSettingsChanged?() }
    }
    var audioVolume: Double = 0.0 {
        didSet { guard !isLoading else { return }; save(); onAudioSettingsChanged?() }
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
        d.set(silentAudioEnabled, forKey: "silentAudioEnabled")
        d.set(audioVolume, forKey: "audioVolume")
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
        if d.object(forKey: "silentAudioEnabled") != nil {
            silentAudioEnabled = d.bool(forKey: "silentAudioEnabled")
        }
        if d.object(forKey: "audioVolume") != nil {
            audioVolume = d.double(forKey: "audioVolume")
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
