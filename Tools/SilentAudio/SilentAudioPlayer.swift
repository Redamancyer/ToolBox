import AVFoundation
import Foundation

final class SilentAudioPlayer {
    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    private var silentBuffer: AVAudioPCMBuffer?
    private var toneBuffer: AVAudioPCMBuffer?
    private let audioFormat: AVAudioFormat?
    private var isPlaying = false
    private var currentVolume: Float = 0.0

    var volume: Float = 0.0 {
        didSet {
            guard oldValue != volume else { return }
            currentVolume = volume
            playerNode.volume = volume
            if isPlaying { switchBuffer() }
        }
    }

    init() {
        audioFormat = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)
        setupEngine()
        buildBuffers()
    }

    private func setupEngine() {
        guard let audioFormat else { return }
        engine.attach(playerNode)
        engine.connect(playerNode, to: engine.mainMixerNode, format: audioFormat)
        engine.prepare()
    }

    private func buildBuffers() {
        guard let audioFormat else { return }
        let frameCount = AVAudioFrameCount(audioFormat.sampleRate)

        if let buf = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: frameCount) {
            buf.frameLength = frameCount
            if let data = buf.floatChannelData {
                memset(data[0], 0, Int(frameCount) * MemoryLayout<Float>.size)
            }
            silentBuffer = buf
        }

        if let buf = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: frameCount) {
            buf.frameLength = frameCount
            if let data = buf.floatChannelData {
                for i in 0..<Int(frameCount) {
                    data[0][i] = Float(sin(2.0 * Double.pi * 440.0 * Double(i) / audioFormat.sampleRate))
                }
            }
            toneBuffer = buf
        }
    }

    private func switchBuffer() {
        playerNode.stop()
        guard let buf = currentVolume > 0 ? toneBuffer : silentBuffer else { return }
        playerNode.scheduleBuffer(buf, at: nil, options: .loops)
        playerNode.play()
    }

    func start() {
        guard !isPlaying else { return }
        guard let buf = currentVolume > 0 ? toneBuffer : silentBuffer else { return }
        do {
            try engine.start()
            playerNode.volume = currentVolume
            playerNode.scheduleBuffer(buf, at: nil, options: .loops)
            playerNode.play()
            isPlaying = true
        } catch {
            print("SilentAudioPlayer failed to start: \(error)")
        }
    }

    func stop() {
        guard isPlaying else { return }
        playerNode.stop()
        engine.stop()
        isPlaying = false
    }
}
