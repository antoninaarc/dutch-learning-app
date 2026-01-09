import Foundation

class ConversationService: ObservableObject {
    @Published var isLoading = false
    
    // MODO DEMO: Respuestas pre-programadas inteligentes
    func sendMessage(
        userMessage: String,
        userLevel: UserLevel,
        direction: LearningDirection
    ) async -> ChatMessage {
        isLoading = true
        
        // Simular delay de API
        try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 segundo
        
        isLoading = false
        
        let response = generateDemoResponse(
            userMessage: userMessage,
            level: userLevel,
            direction: direction
        )
        
        return response
    }
    
    private func generateDemoResponse(
        userMessage: String,
        level: UserLevel,
        direction: LearningDirection
    ) -> ChatMessage {
        
        let lowerMessage = userMessage.lowercased()
        
        // Respuestas contextuales inteligentes
        if lowerMessage.contains("hola") || lowerMessage.contains("hello") || lowerMessage.contains("hallo") {
            if direction == .spanishToDutch {
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "Hallo! Hoe gaat het met je?",
                    translationText: "¡Hola! ¿Cómo estás?"
                )
            } else {
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "¡Hola! ¿Cómo estás?",
                    translationText: "Hallo! Hoe gaat het met je?"
                )
            }
        }
        
        if lowerMessage.contains("bien") || lowerMessage.contains("good") || lowerMessage.contains("goed") {
            if direction == .spanishToDutch {
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "Dat is geweldig! Wat wil je vandaag leren?",
                    translationText: "¡Eso es genial! ¿Qué quieres aprender hoy?"
                )
            } else {
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "¡Eso es genial! ¿Qué quieres aprender hoy?",
                    translationText: "Dat is geweldig! Wat wil je vandaag leren?"
                )
            }
        }
        
        if lowerMessage.contains("nombre") || lowerMessage.contains("name") || lowerMessage.contains("naam") {
            if direction == .spanishToDutch {
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "Mijn naam is DutchBot. Ik help je Nederlands te leren!",
                    translationText: "Mi nombre es DutchBot. ¡Te ayudo a aprender holandés!"
                )
            } else {
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "Mi nombre es DutchBot. ¡Te ayudo a aprender español!",
                    translationText: "Mijn naam is DutchBot. Ik help je Spaans te leren!"
                )
            }
        }
        
        if lowerMessage.contains("comida") || lowerMessage.contains("food") || lowerMessage.contains("eten") {
            if direction == .spanishToDutch {
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "Ik hou van Nederlandse kaas en stroopwafels!",
                    translationText: "¡Me encanta el queso holandés y los stroopwafels!"
                )
            } else {
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "¡Me encanta la paella y las tapas!",
                    translationText: "Ik hou van paella en tapas!"
                )
            }
        }
        
        if lowerMessage.contains("ayuda") || lowerMessage.contains("help") || lowerMessage.contains("hulp") {
            if direction == .spanishToDutch {
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "Natuurlijk! Ik kan je helpen met woordenschat, grammatica en uitspraak.",
                    translationText: "¡Por supuesto! Puedo ayudarte con vocabulario, gramática y pronunciación."
                )
            } else {
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "¡Claro! Puedo ayudarte con vocabulario, gramática y pronunciación.",
                    translationText: "Natuurlijk! Ik kan je helpen met woordenschat, grammatica en uitspraak."
                )
            }
        }
        
        // Respuestas por nivel
        if direction == .spanishToDutch {
            switch level {
            case .noKnowledge:
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "Goed! Laten we beginnen met eenvoudige woorden.",
                    translationText: "¡Bien! Empecemos con palabras simples."
                )
            case .beginner:
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "Dat is interessant! Wil je meer leren over dagelijkse gesprekken?",
                    translationText: "¡Eso es interesante! ¿Quieres aprender más sobre conversaciones diarias?"
                )
            case .intermediate:
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "Uitstekend! Laten we complexere onderwerpen bespreken.",
                    translationText: "¡Excelente! Hablemos de temas más complejos."
                )
            case .advanced:
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "Indrukwekkend! Je Nederlands wordt steeds beter.",
                    translationText: "¡Impresionante! Tu holandés está mejorando mucho."
                )
            }
        } else {
            switch level {
            case .noKnowledge:
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "¡Perfecto! Empecemos con lo básico.",
                    translationText: "Perfect! Laten we beginnen met de basis."
                )
            case .beginner:
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "¡Genial! ¿Quieres practicar más frases útiles?",
                    translationText: "Geweldig! Wil je meer nuttige zinnen oefenen?"
                )
            case .intermediate:
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "¡Muy bien! Podemos hablar de temas más avanzados.",
                    translationText: "Heel goed! We kunnen over meer geavanceerde onderwerpen praten."
                )
            case .advanced:
                return ChatMessage(
                    sender: .assistant,
                    primaryText: "¡Fantástico! Tu español es excelente.",
                    translationText: "Fantastisch! Je Spaans is uitstekend."
                )
            }
        }
    }
}
