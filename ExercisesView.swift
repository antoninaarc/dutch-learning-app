import SwiftUI

struct ExercisesView: View {
    @Binding var direction: LearningDirection
    @State private var exercises = exerciseDatabase
    @State private var currentIndex = 0
    @State private var selectedAnswer: String?
    @State private var showResult = false
    @State private var score = 0
    @State private var selectedLevel: UserLevel = .beginner
    
    var filteredExercises: [Exercise] {
        exercises.filter { $0.level == selectedLevel && $0.direction == direction }
    }
    
    var currentExercise: Exercise? {
        guard !filteredExercises.isEmpty && currentIndex < filteredExercises.count else {
            return nil
        }
        return filteredExercises[currentIndex]
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Selector de nivel
                levelPicker
                
                // Progreso
                progressView
                
                if let exercise = currentExercise {
                    exerciseContent(exercise)
                } else {
                    completionView
                }
            }
            .padding()
            .navigationTitle("Ejercicios")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var levelPicker: some View {
        Picker("Nivel", selection: $selectedLevel) {
            ForEach(UserLevel.allCases, id: \.self) { level in
                Text(level.rawValue).tag(level)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
        .onChange(of: selectedLevel) { _ in
            resetExercises()
        }
    }
    
    private var progressView: some View {
        HStack {
            Text("Puntuación: \(score)/\(filteredExercises.count)")
                .font(.headline)
                .foregroundColor(.orange)
            
            Spacer()
            
            Text("Pregunta \(min(currentIndex + 1, filteredExercises.count))/\(filteredExercises.count)")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
    
    private func exerciseContent(_ exercise: Exercise) -> some View {
        VStack(spacing: 30) {
            // Pregunta
            VStack(spacing: 12) {
                Text(exercise.question)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .padding(20)
                    .frame(maxWidth: .infinity)
                    .background(
                        LinearGradient(
                            colors: [Color.orange.opacity(0.15), Color.orange.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(20)
            }
            
            // Opciones
            VStack(spacing: 15) {
                ForEach(exercise.options, id: \.self) { option in
                    OptionButton(
                        text: option,
                        isSelected: selectedAnswer == option,
                        isCorrect: showResult && option == exercise.correctAnswer,
                        isWrong: showResult && selectedAnswer == option && option != exercise.correctAnswer,
                        action: {
                            if !showResult {
                                selectedAnswer = option
                            }
                        }
                    )
                }
            }
            
            Spacer()
            
            // Botones de acción
            if !showResult {
                Button(action: checkAnswer) {
                    Text("Verificar")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(selectedAnswer != nil ? Color.orange : Color.gray)
                        .cornerRadius(15)
                }
                .disabled(selectedAnswer == nil)
            } else {
                resultView
            }
        }
    }
    
    private var resultView: some View {
        VStack(spacing: 15) {
            if selectedAnswer == currentExercise?.correctAnswer {
                VStack(spacing: 8) {
                    Text("¡Correcto! 🎉")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                    
                    Text("¡Sigue así!")
                        .font(.body)
                        .foregroundColor(.secondary)
                }
            } else {
                VStack(spacing: 8) {
                    Text("Incorrecto 😔")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                    
                    if let correct = currentExercise?.correctAnswer {
                        Text("La respuesta correcta es:")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text(correct)
                            .font(.body)
                            .fontWeight(.semibold)
                            .foregroundColor(.green)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(10)
                    }
                }
            }
            
            Button(action: nextExercise) {
                Text(currentIndex < filteredExercises.count - 1 ? "Siguiente" : "Finalizar")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(15)
            }
        }
    }
    
    private var completionView: some View {
        VStack(spacing: 30) {
            Text("¡Ejercicios completados!")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Tu puntuación:")
                .font(.headline)
                .foregroundColor(.secondary)
            
            ZStack {
                Circle()
                    .stroke(Color.orange.opacity(0.2), lineWidth: 20)
                    .frame(width: 200, height: 200)
                
                Circle()
                    .trim(from: 0, to: CGFloat(score) / CGFloat(max(filteredExercises.count, 1)))
                    .stroke(Color.orange, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
                
                VStack(spacing: 8) {
                    Text("\(score)/\(filteredExercises.count)")
                        .font(.system(size: 50, weight: .bold))
                        .foregroundColor(.orange)
                    
                    Text(scorePercentage)
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
            }
            
            Button(action: resetExercises) {
                Text("Reintentar")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .cornerRadius(15)
            }
        }
    }
    
    private var scorePercentage: String {
        let percentage = (Double(score) / Double(max(filteredExercises.count, 1))) * 100
        return String(format: "%.0f%%", percentage)
    }
    
    private func checkAnswer() {
        showResult = true
        if selectedAnswer == currentExercise?.correctAnswer {
            score += 1
        }
    }
    
    private func nextExercise() {
        if currentIndex < filteredExercises.count - 1 {
            currentIndex += 1
            selectedAnswer = nil
            showResult = false
        } else {
            currentIndex = filteredExercises.count
        }
    }
    
    private func resetExercises() {
        currentIndex = 0
        selectedAnswer = nil
        showResult = false
        score = 0
        exercises.shuffle()
    }
}

struct OptionButton: View {
    let text: String
    let isSelected: Bool
    let isCorrect: Bool
    let isWrong: Bool
    let action: () -> Void
    
    var backgroundColor: Color {
        if isCorrect {
            return .green.opacity(0.2)
        } else if isWrong {
            return .red.opacity(0.2)
        } else if isSelected {
            return .orange.opacity(0.2)
        } else {
            return Color(.systemGray6)
        }
    }
    
    var borderColor: Color {
        if isCorrect {
            return .green
        } else if isWrong {
            return .red
        } else if isSelected {
            return .orange
        } else {
            return .clear
        }
    }
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(text)
                    .font(.body)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
                
                Spacer()
                
                if isCorrect {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.title3)
                } else if isWrong {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.red)
                        .font(.title3)
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(backgroundColor)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderColor, lineWidth: 2)
            )
        }
    }
}

// Base de datos de ejercicios
let exerciseDatabase: [Exercise] = [
    // Español → Holandés - Sin conocimiento
    Exercise(
        question: "¿Cómo se dice 'Hola' en holandés?",
        correctAnswer: "Hallo",
        options: ["Hallo", "Bonjour", "Ciao", "Hello"],
        level: .noKnowledge,
        direction: .spanishToDutch
    ),
    Exercise(
        question: "¿Cómo se dice 'Gracias' en holandés?",
        correctAnswer: "Dank je wel",
        options: ["Dank je wel", "Merci", "Grazie", "Danke"],
        level: .noKnowledge,
        direction: .spanishToDutch
    ),
    Exercise(
        question: "¿Cómo se dice 'Adiós' en holandés?",
        correctAnswer: "Tot ziens",
        options: ["Tot ziens", "Au revoir", "Arrivederci", "Tschüss"],
        level: .noKnowledge,
        direction: .spanishToDutch
    ),
    
    // Holandés → Español - Sin conocimiento
    Exercise(
        question: "¿Qué significa 'Goedemorgen'?",
        correctAnswer: "Buenos días",
        options: ["Buenos días", "Buenas tardes", "Buenas noches", "Hola"],
        level: .noKnowledge,
        direction: .dutchToSpanish
    ),
    Exercise(
        question: "¿Qué significa 'water'?",
        correctAnswer: "agua",
        options: ["agua", "vino", "café", "té"],
        level: .noKnowledge,
        direction: .dutchToSpanish
    ),
    
    // Español → Holandés - Principiante
    Exercise(
        question: "Completa: Ik ___ Jan. (Yo soy Jan)",
        correctAnswer: "ben",
        options: ["ben", "bent", "is", "zijn"],
        level: .beginner,
        direction: .spanishToDutch
    ),
    Exercise(
        question: "¿Cómo se dice 'Tengo hambre' en holandés?",
        correctAnswer: "Ik heb honger",
        options: ["Ik heb honger", "Ik ben honger", "Ik wil honger", "Ik moet honger"],
        level: .beginner,
        direction: .spanishToDutch
    ),
    
    // Holandés → Español - Principiante
    Exercise(
        question: "¿Qué significa 'Ik woon in Amsterdam'?",
        correctAnswer: "Vivo en Ámsterdam",
        options: ["Vivo en Ámsterdam", "Trabajo en Ámsterdam", "Viajo a Ámsterdam", "Estoy en Ámsterdam"],
        level: .beginner,
        direction: .dutchToSpanish
    ),
    
    // Español → Holandés - Intermedio
    Exercise(
        question: "¿Cuál es el pasado de 'gaan' (ir)?",
        correctAnswer: "ging",
        options: ["ging", "gegaan", "gaat", "gaan"],
        level: .intermediate,
        direction: .spanishToDutch
    ),
    
    // Holandés → Español - Intermedio
    Exercise(
        question: "¿Qué significa 'Ik zou graag een kopje koffie willen'?",
        correctAnswer: "Me gustaría una taza de café",
        options: ["Me gustaría una taza de café", "Tengo una taza de café", "Quiero café", "Bebo café"],
        level: .intermediate,
        direction: .dutchToSpanish
    )
]
