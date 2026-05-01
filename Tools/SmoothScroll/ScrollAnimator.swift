import CoreGraphics
import QuartzCore
import Foundation

final class ScrollAnimator {
    private let queue = DispatchQueue(label: "com.toolbox.scroll", qos: .userInteractive)
    private var timer: DispatchSourceTimer?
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
    private static let frameInterval: UInt64 = 8_000_000

    init() {
        eventSource = CGEventSource(stateID: .hidSystemState)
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
            animationDuration = durationSeconds
            animationStartTime = CACurrentMediaTime()

            if !isRunning {
                startTimer()
            }
        }
    }

    func stop() {
        queue.async { [self] in
            stopTimer()
        }
    }

    private func startTimer() {
        isRunning = true
        let t = DispatchSource.makeTimerSource(flags: .strict, queue: queue)
        t.schedule(deadline: .now(), repeating: .nanoseconds(Int(Self.frameInterval)))
        t.setEventHandler { [weak self] in
            self?.timerFired()
        }
        timer = t
        t.resume()
    }

    private func stopTimer() {
        timer?.cancel()
        timer = nil
        isRunning = false
        totalPixels = 0
        animatedSoFar = 0
        subPixelAccumulator = 0
        lastDirection = 0
    }

    private func timerFired() {
        guard isRunning else { return }

        let now = CACurrentMediaTime()
        let elapsed = now - animationStartTime
        let t = min(elapsed / animationDuration, 1.0)
        let eased = 1.0 - pow(1.0 - t, 3.0)

        let targetPixels = totalPixels * eased
        let frameDelta = targetPixels - animatedSoFar
        animatedSoFar = targetPixels

        let withAccum = frameDelta + subPixelAccumulator
        let discrete = withAccum.rounded(.towardZero)
        subPixelAccumulator = withAccum - discrete

        if discrete != 0 {
            postScroll(Int(discrete))
        }

        if t >= 1.0 {
            stopTimer()
        }
    }

    private func postScroll(_ pixels: Int) {
        let axis1: Int32 = currentAxis == 1 ? Int32(pixels) : 0
        let axis2: Int32 = currentAxis == 2 ? Int32(pixels) : 0

        guard let event = CGEvent(
            scrollWheelEvent2Source: eventSource,
            units: .pixel,
            wheelCount: 2,
            wheel1: axis1,
            wheel2: axis2,
            wheel3: 0
        ) else { return }

        event.setIntegerValueField(CGEventField.scrollWheelEventIsContinuous, value: 1)
        event.post(tap: CGEventTapLocation.cghidEventTap)
    }
}
