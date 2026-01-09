import SwiftUI

struct ConversationView: View {
    @Binding var direction: LearningDirection
    @StateObject private var ttsService = TextToSpeechService()
    @StateObject private var conversationService = ConversationService()
    
    @State private var messages: [ChatMessage] = []
    @State private var userInput = ""
    @State private var selectedLevel: UserLevel = .beginner
    @State private var showTranslation = true
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header con selector de nivel
                headerView
                
                // Mensajes
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(messages) { message in
                                MessageBubbleView(
                                    message: message,
                                    showTranslation: showTranslation,
                                    direction: direction,
                                    ttsService: ttsService
                                )
                                .id(message.id)
                            }
                        }
                        .padding()
                    }
                    .onChange(of: messages.count) { _ in
                        if let lastMessage = messages.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
                // Input bar
                inputBar
            }
            .navigationTitle(direction == .spanishToDutch ? "Aprende Holandés" : "Leer Spaans")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showTranslation.toggle() }) {
                        Image(systemName: showTranslation ? "eye.fill" : "eye.slash.fill")
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: clearChat) {
                        Image(systemName: "trash")
                    }
                }
            }
            .onAppear {
                if messages.isEmpty {
                    loadWelcomeMessage()
                }
            }
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 8) {
            HStack {
                Text("📚 Nivel:")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Picker("Nivel", selection: $selectedLevel) {
                    ForEach(UserLevel.allCases, id: \.self) { level in
                        Text(level.rawValue).tag(level)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 8)
            
            Text("💡 MODO DEMO: Respuestas inteligentes sin API")
                .font(.caption)
                .foregroundColor(.orange)
                .padding(.horizontal)
                .padding(.bottom, 8)
        }
        .background(Color(.systemGray6))
    }
    
    private var inputBar: some View {
        HStack(spacing: 12) {
            TextField(direction == .spanishToDutch ? "Escribe en español..." : "Schrijf in het Nederlands...", text: $userInput)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .disabled(conversationService.isLoading)
            
            Button(action: sendMessage) {
                if conversationService.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                } else {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title2)
                        .foregroundColor(.orange)
                }
            }
            .disabled(userInput.trimmingCharacters(in: .whitespaces).isEmpty || conversationService.isLoading)
        }
        .padding()
        .background(Color(.systemBackground))
    }
    
    private func sendMessage() {
        let messageText = userInput.trimmingCharacters(in: .whitespaces)
        guard !messageText.isEmpty else { return }
        
        // Agregar mensaje del usuario
        let userMessage = ChatMessage(
            sender: .user,
            primaryText: messageText,
            translationText: messageText
        )
        messages.append(userMessage)
        userInput = ""
        
        // Obtener respuesta
        Task {
            let response = await conversationService.sendMessage(
                userMessage: messageText,
                userLevel: selectedLevel,
                direction: direction
            )
            
            await MainActor.run {
                messages.append(response)
                // Auto-reproducir respuesta
                let language = direction == .spanishToDutch ? "nl-NL" : "es-ES"
                ttsService.speak(response.primaryText, language: language)
            }
        }
    }
    
    private func loadWelcomeMessage() {
        let welcome: ChatMessage
        if direction == .spanishToDutch {
            welcome = ChatMessage(
                sender: .assistant,
                primaryText: "Hallo! Welkom bij je Nederlandse les!",
                translationText: "¡Hola! ¡Bienvenido a tu clase de holandés!"
            )
        } else {
            welcome = ChatMessage(
                sender: .assistant,
                primaryText: "¡Hola! ¡Bienvenido a tu clase de español!",
                translationText: "Hallo! Welkom bij je Spaanse les!"
            )
        }
        messages.append(welcome)
    }
    
    private func clearChat() {
        messages.removeAll()
        loadWelcomeMessage()
    }
}

struct MessageBubbleView: View {
    let message: ChatMessage
    let showTranslation: Bool
    let direction: LearningDirection
    let ttsService: TextToSpeechService
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if message.sender == .assistant {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .top, spacing: 8) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(message.primaryText)
                                .font(.body)
                                .padding(12)
                                .background(Color.orange.opacity(0.15))
                                .cornerRadius(16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                                )
                            
                            if showTranslation {
                                Text(message.translationText)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .padding(.leading, 12)
                            }
                        }
                        
                        Button(action: {
                            let language = direction == .spanishToDutch ? "nl-NL" : "es-ES"
                            ttsService.speak(message.primaryText, language: language)
                        }) {
                            Image(systemName: ttsService.isSpeaking ? "speaker.wave.3.fill" : "speaker.wave.2.fill")
                                .foregroundColor(.orange)
                                .font(.title3)
                        }
                    }
                }
                Spacer()
            } else {
                Spacer()
                Text(message.primaryText)
                    .font(.body)
                    .padding(12)
                    .background(Color.blue.opacity(0.15))
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                    )
            }
        }
    }
}
