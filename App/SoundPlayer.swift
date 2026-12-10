import AVFoundation

/// Riproduce i suoni dell'app. Categoria .playback: suona anche in modalità silenziosa.
final class SoundPlayer {
    private var player: AVAudioPlayer?

    static func configureSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
    }

    func play(_ name: String, loop: Bool) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav") else { return }
        Self.configureSession()
        player?.stop()
        player = try? AVAudioPlayer(contentsOf: url)
        player?.numberOfLoops = loop ? -1 : 0
        player?.volume = 1
        player?.play()
    }

    func stop() {
        player?.stop()
        player = nil
    }
}
