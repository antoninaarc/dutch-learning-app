import Foundation

// MARK: - Language Settings
enum LearningDirection: String, CaseIterable {
    case spanishToDutch = "Español → Holandés"
    case dutchToSpanish = "Holandés → Español"
}

enum UserLevel: String, CaseIterable, Codable {
    case noKnowledge = "Sin conocimiento"
    case beginner = "Principiante"
    case intermediate = "Intermedio"
    case advanced = "Avanzado"
}

// MARK: - Chat Messages
enum MessageSender {
    case user
    case assistant
}

struct ChatMessage: Identifiable {
    let id = UUID()
    let sender: MessageSender
    let primaryText: String      // Texto en el idioma que se está aprendiendo
    let translationText: String  // Traducción
    let timestamp = Date()
}

// MARK: - Flashcard
struct Flashcard: Identifiable {
    let id = UUID()
    let dutch: String
    let spanish: String
    let category: String
    let pronunciation: String  // Pronunciación fonética
    var mastered: Bool = false
    
    func getQuestion(for direction: LearningDirection) -> String {
        return direction == .spanishToDutch ? spanish : dutch
    }
    
    func getAnswer(for direction: LearningDirection) -> String {
        return direction == .spanishToDutch ? dutch : spanish
    }
}

// MARK: - Exercise
struct Exercise: Identifiable {
    let id = UUID()
    let question: String
    let correctAnswer: String
    let options: [String]
    let level: UserLevel
    let direction: LearningDirection
}
