import CoreGraphics
import CoreVideo
import QuartzCore
import Foundation

final class ScrollAnimator {
    private let queue = DispatchQueue(label: "com.toolbox.scroll", qos: .userInteractive)
    private var displayLink: CVDisplayLink?
    private var eventSource: CGEventSource?

    private var isRunning = false
    private var animationStartTime: Double = 0
    private var animationDuration: Double = 0.275
    private var totalPixels: Double = 0
    private var animatedSoFar: Double = 0
    private var subPixelAccumulator: Double = 0
    private var currentAxis: Int = 1
    private var lastDirection: Int = 0

    var durationSeconds: Double = 0.275
    var pixelMultiplier: Double = 1.0

    private static let basePixelsPerLine: Double = 10.0

    init() {
        eventSource = CGEventSource(stateID: .hidSystemState)
        setupDisplayLink()
    }

    deinit {
        stopDisplayLink()
    }

    func addScrollDelta(_ lineDelta: Int, axis: Int) {
        queue.async { [self] in
            let direction = lineDelta > 0 ? 1 : -1
            if lastDirection != 0 && direction != lastDirection && isRunning {
                totalPixels = 0
                animatedSoFar = 0
                subPixelAccumulator = 0
            }
            lastDirection = direction
            currentAxis = axis

            let newPixels = Double(lineDelta) * pixelMultiplier * Self.basePixelsPerLine

            if isRunning {
                let remaining = totalPixels - animatedSoFar
                totalPixels = remaining + newPixels
            } else {
                totalPixels = newPixels
            }

            animatedSoFar = 0
            subPixelAccumulator = 0
            animationStartTime = CACurrentMediaTime()
            animationDuration = durationSeconds

            if !isRunning {
                startDisplayLink()
            }
        }
    }

    func stop() {
        queue.async { [self] in
            stopDisplayLink()
            totalPixels = 0
            animatedSoFar = 0
            subPixelAccumulator = 0
            lastDirection = 0
        }
    }

    // MARK: - DisplayLink

    private func setupDisplayLink() {
        CVDisplayLinkCreateWithActiveCGDisplays(&displayLink)
        guard let displayLink else { return }

        let callback: CVDisplayLinkOutputCallback = { _, _, _, _, _, userInfo -> CVReturn in
            let animator = Unmanaged<ScrollAnimator>.fromOpaque(userInfo!).takeUnretainedValue()
            animator.displayLinkFired()
            return kCVReturnSuccess
        }

        let pointer = Unmanaged.passUnretained(self).toOpaque()
        CVDisplayLinkSetOutputCallback(displayLink, callback, pointer)
    }

    private func startDisplayLink() {
        guard let displayLink, !isRunning else { return }
        isRunning = true
        CVDisplayLinkStart(displayLink)
    }

    private func stopDisplayLink() {
        guard let displayLink, isRunning else { return }
        isRunning = false
        CVDisplayLinkStop(displayLink)
    }

    private func displayLinkFired() {
        queue.async { [self] in
            guard isRunning else { return }

            let now = CACurrentMediaTime()
            var t = (now - animationStartTime) / animationDuration
            t = min(max(t, 0), 1)

            let inv = 1.0 - t
            let progress = 1.0 - inv * inv * inv

            let targetPixels = totalPixels * progress
            let rawDelta = targetPixels - animatedSoFar
            animatedSoFar = targetPixels

            let accumulated = rawDelta + subPixelAccumulator
            let intDelta = Int(accumulated.rounded(.toNearestOrAwayFromZero))
            subPixelAccumulator = accumulated - Double(intDelta)

            if intDelta != 0 {
                postScroll(deltaY: currentAxis == 1 ? intDelta : 0,
                           deltaX: currentAxis == 2 ? intDelta : 0)
            }

            if t >= 1.0 {
                stopDisplayLink()
                lastDirection = 0
            }
        }
    }

    // MARK: - Event Posting

    private func postScroll(deltaY: Int, deltaX: Int) {
        guard let event = CGEvent(scrollWheelEvent2Source: eventSource,
                                  units: .pixel, wheelCount: 2,
                                  wheel1: 0, wheel2: 0, wheel3: 0) else { return }
        event.setIntegerValueField(.scrollWheelEventPointDeltaAxis1, value: Int64(deltaY))
        event.setIntegerValueField(.scrollWheelEventPointDeltaAxis2, value: Int64(deltaX))
        event.setIntegerValueField(.scrollWheelEventIsContinuous, value: 1)
        event.setIntegerValueField(.scrollWheelEventFixedPtDeltaAxis1, value: Int64(Double(deltaY) * 65536.0))
        event.setIntegerValueField(.scrollWheelEventFixedPtDeltaAxis2, value: Int64(Double(deltaX) * 65536.0))
        event.post(tap: .cgSessionEventTap)
    }
}
