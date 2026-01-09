import SwiftUI

struct FlashcardsView: View {
    @Binding var direction: LearningDirection
    @StateObject private var ttsService = TextToSpeechService()
    @State private var flashcards = flashcardDatabase
    @State private var currentIndex = 0
    @State private var showAnswer = false
    @State private var selectedCategory = "Todos"
    @State private var offset: CGSize = .zero
    
    var filteredFlashcards: [Flashcard] {
        if selectedCategory == "Todos" {
            return flashcards
        }
        return flashcards.filter { $0.category == selectedCategory }
    }
    
    var categories: [String] {
        var cats = Set(flashcards.map { $0.category })
        cats.insert("Todos")
        return Array(cats).sorted()
    }
    
    var currentCard: Flashcard? {
        guard !filteredFlashcards.isEmpty && currentIndex < filteredFlashcards.count else {
            return nil
        }
        return filteredFlashcards[currentIndex]
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Selector de categoría
                categoryPicker
                
                // Contador de progreso
                if !filteredFlashcards.isEmpty {
                    Text("\(currentIndex + 1) / \(filteredFlashcards.count)")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Tarjeta
                if let card = currentCard {
                    FlashcardCardView(
                        card: card,
                        direction: direction,
                        showAnswer: $showAnswer,
                        ttsService: ttsService
                    )
                    .offset(offset)
                    .rotationEffect(.degrees(Double(offset.width / 20)))
                    .gesture(
                        DragGesture()
                            .onChanged { gesture in
                                offset = gesture.translation
                            }
                            .onEnded { _ in
                                if abs(offset.width) > 100 {
                                    // Swipe detectado
                                    if offset.width > 0 {
                                        nextCard()
                                    } else {
                                        previousCard()
                                    }
                                }
                                offset = .zero
                            }
                    )
                    .onTapGesture {
                        withAnimation(.spring()) {
                            showAnswer.toggle()
                        }
                    }
                } else {
                    Text("No hay tarjetas disponibles")
                        .foregroundColor(.secondary)
                        .font(.headline)
                }
                
                Spacer()
                
                // Botones de navegación
                navigationButtons
            }
            .padding()
            .navigationTitle("Vocabulario")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: shuffleCards) {
                        Image(systemName: "shuffle")
                    }
                }
            }
        }
    }
    
    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(categories, id: \.self) { category in
                    Button(action: {
                        selectedCategory = category
                        currentIndex = 0
                        showAnswer = false
                    }) {
                        Text(category)
                            .font(.subheadline)
                            .fontWeight(selectedCategory == category ? .bold : .regular)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(selectedCategory == category ? Color.orange : Color(.systemGray5))
                            .foregroundColor(selectedCategory == category ? .white : .primary)
                            .cornerRadius(20)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
    
    private var navigationButtons: some View {
        HStack(spacing: 40) {
            Button(action: previousCard) {
                Image(systemName: "arrow.left.circle.fill")
                    .font(.system(size: 50))
                    .foregroundColor(currentIndex > 0 ? .orange : .gray)
            }
            .disabled(currentIndex == 0)
            
            Button(action: {
                withAnimation(.spring()) {
                    showAnswer.toggle()
                }
            }) {
                Image(systemName: showAnswer ? "eye.slash.circle.fill" : "eye.circle.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.blue)
            }
            
            Button(action: nextCard) {
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 50))
                    .foregroundColor(currentIndex < filteredFlashcards.count - 1 ? .orange : .gray)
            }
            .disabled(filteredFlashcards.isEmpty || currentIndex >= filteredFlashcards.count - 1)
        }
        .padding(.bottom, 20)
    }
    
    private func nextCard() {
        if currentIndex < filteredFlashcards.count - 1 {
            withAnimation {
                currentIndex += 1
                showAnswer = false
            }
        }
    }
    
    private func previousCard() {
        if currentIndex > 0 {
            withAnimation {
                currentIndex -= 1
                showAnswer = false
            }
        }
    }
    
    private func shuffleCards() {
        flashcards.shuffle()
        currentIndex = 0
        showAnswer = false
    }
}

struct FlashcardCardView: View {
    let card: Flashcard
    let direction: LearningDirection
    @Binding var showAnswer: Bool
    let ttsService: TextToSpeechService
    
    var questionText: String {
        direction == .spanishToDutch ? card.spanish : card.dutch
    }
    
    var answerText: String {
        direction == .spanishToDutch ? card.dutch : card.spanish
    }
    
    var questionLanguage: String {
        direction == .spanishToDutch ? "es-ES" : "nl-NL"
    }
    
    var answerLanguage: String {
        direction == .spanishToDutch ? "nl-NL" : "es-ES"
    }
    
    var body: some View {
        ZStack {
            // Fondo de la tarjeta
            RoundedRectangle(cornerRadius: 25)
                .fill(
                    LinearGradient(
                        colors: [Color.orange.opacity(0.1), Color.orange.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                .frame(maxWidth: .infinity)
                .frame(height: 400)
            
            // Contenido
            VStack(spacing: 20) {
                // Flag y speaker
                HStack {
                    Text(showAnswer ? (direction == .spanishToDutch ? "🇳🇱" : "🇪🇸") : (direction == .spanishToDutch ? "🇪🇸" : "🇳🇱"))
                        .font(.system(size: 50))
                    
                    Spacer()
                    
                    Button(action: {
                        let textToSpeak = showAnswer ? answerText : questionText
                        let language = showAnswer ? answerLanguage : questionLanguage
                        ttsService.speak(textToSpeak, language: language)
                    }) {
                        Image(systemName: ttsService.isSpeaking ? "speaker.wave.3.circle.fill" : "speaker.wave.2.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.orange)
                    }
                }
                .padding(.horizontal, 30)
                .padding(.top, 20)
                
                Spacer()
                
                // Texto principal
                Text(showAnswer ? answerText : questionText)
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primary)
                    .padding(.horizontal, 30)
                
                // Pronunciación (solo para holandés)
                if showAnswer && direction == .spanishToDutch {
                    Text("[\(card.pronunciation)]")
                        .font(.system(size: 18, design: .monospaced))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 30)
                }
                
                if !showAnswer && direction == .dutchToSpanish {
                    Text("[\(card.pronunciation)]")
                        .font(.system(size: 18, design: .monospaced))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 30)
                }
                
                Spacer()
                
                // Categoría
                Text(card.category)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(Color.orange.opacity(0.3))
                    .cornerRadius(12)
                
                // Instrucción
                Text(showAnswer ? "👆 Toca para ver la pregunta" : "👆 Toca para ver la respuesta")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 20)
            }
        }
        .rotation3DEffect(
            .degrees(showAnswer ? 180 : 0),
            axis: (x: 0, y: 1, z: 0)
        )
        .padding(.horizontal, 20)
    }
}
