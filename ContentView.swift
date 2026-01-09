import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @AppStorage("learningDirection") private var learningDirection = LearningDirection.spanishToDutch
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ConversationView(direction: $learningDirection)
                .tabItem {
                    Label("Chat", systemImage: "message.fill")
                }
                .tag(0)
            
            FlashcardsView(direction: $learningDirection)
                .tabItem {
                    Label("Vocabulario", systemImage: "rectangle.stack.fill")
                }
                .tag(1)
            
            ExercisesView(direction: $learningDirection)
                .tabItem {
                    Label("Ejercicios", systemImage: "pencil.line")
                }
                .tag(2)
            
            SettingsView(direction: $learningDirection)
                .tabItem {
                    Label("Ajustes", systemImage: "gear")
                }
                .tag(3)
        }
        .accentColor(.orange)
    }
}
