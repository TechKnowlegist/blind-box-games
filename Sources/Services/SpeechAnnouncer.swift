import AVFoundation

final class SpeechAnnouncer {
    private let synthesizer = AVSpeechSynthesizer()

    func speak(_ text: String) {
        // Cut off whatever's still talking rather than queuing behind it —
        // starting a new round should always interrupt, never wait.
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate
        synthesizer.speak(utterance)
    }
}
