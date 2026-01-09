import AVFoundation

class TextToSpeechService: ObservableObject {
    private let synthesizer = AVSpeechSynthesizer()
    @Published var isSpeaking = false
    
    func speak(_ text: String, language: String, rate: Float = 0.45) {
        stop()
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language)
        utterance.rate = rate
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        
        isSpeaking = true
        synthesizer.speak(utterance)
        
        // Auto-reset después de hablar
        DispatchQueue.main.asyncAfter(deadline: .now() + Double(text.count) * 0.08) {
            self.isSpeaking = false
        }
    }
    
    func speakDutch(_ text: String) {
        speak(text, language: "nl-NL", rate: 0.4)
    }
    
    func speakSpanish(_ text: String) {
        speak(text, language: "es-ES", rate: 0.45)
    }
    
    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
            isSpeaking = false
        }
    }
}
