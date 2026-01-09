import SwiftUI

struct SettingsView: View {
    @Binding var direction: LearningDirection
    @AppStorage("userName") private var userName = "Estudiante"
    @AppStorage("useAPI") private var useAPI = false
    @AppStorage("apiKey") private var apiKey = ""
    @State private var showingEditName = false
    @State private var showingAPIInfo = false
    
    var body: some View {
        NavigationView {
            Form {
                // Perfil
                Section(header: Text("Perfil")) {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.orange)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(userName)
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text(direction == .spanishToDutch ? "Aprendiendo Holandés" : "Leer Spaans")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.leading, 10)
                        
                        Spacer()
                        
                        Button(action: { showingEditName = true }) {
                            Image(systemName: "pencil.circle.fill")
                                .foregroundColor(.orange)
                                .font(.title2)
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                // Configuración de idioma
                Section(header: Text("Idioma de aprendizaje")) {
                    Picker("Dirección", selection: $direction) {
                        ForEach(LearningDirection.allCases, id: \.self) { dir in
                            Text(dir.rawValue).tag(dir)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("📚 Modo actual:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(direction == .spanishToDutch ? 
                             "Escribes en español y aprendes holandés" :
                             "Schrijf in het Nederlands en leer Spaans")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                    .padding(.vertical, 4)
                }
                
                // API Configuration
                Section(header: Text("Modo de Conversación")) {
                    Toggle("Usar Claude API", isOn: $useAPI)
                    
                    if useAPI {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("API Key")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            SecureField("sk-ant-api03-...", text: $apiKey)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            
                            Button(action: { showingAPIInfo = true }) {
                                HStack {
                                    Image(systemName: "info.circle")
                                    Text("¿Cómo obtener mi API Key?")
                                }
                                .font(.caption)
                                .foregroundColor(.blue)
                            }
                        }
                        .padding(.vertical, 4)
                    } else {
                        Text("💡 Modo DEMO activo: Respuestas inteligentes pre-programadas")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
                
                // Estadísticas
                Section(header: Text("Tu progreso")) {
                    HStack {
                        Image(systemName: "rectangle.stack.fill")
                            .foregroundColor(.orange)
                        Text("Flashcards disponibles")
                        Spacer()
                        Text("\(flashcardDatabase.count)")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Image(systemName: "pencil.line")
                            .foregroundColor(.blue)
                        Text("Ejercicios disponibles")
                        Spacer()
                        Text("\(exerciseDatabase.count)")
                            .foregroundColor(.secondary)
                    }
                }
                
                // Info
                Section(header: Text("Información")) {
                    Link(destination: URL(string: "https://docs.anthropic.com")!) {
                        HStack {
                            Text("Documentación de Claude")
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    HStack {
                        Text("Versión")
                        Spacer()
                        Text("2.0.0")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Ajustes")
            .sheet(isPresented: $showingEditName) {
                EditNameView(userName: $userName, isPresented: $showingEditName)
            }
            .alert("Obtener API Key", isPresented: $showingAPIInfo) {
                Button("Abrir Console", action: {
                    if let url = URL(string: "https://console.anthropic.com") {
                        UIApplication.shared.open(url)
                    }
                })
                Button("OK", role: .cancel) {}
            } message: {
                Text("1. Ve a console.anthropic.com\n2. Crea una cuenta\n3. Ve a 'API Keys'\n4. Crea una nueva key\n5. Cópiala aquí")
            }
        }
    }
}

struct EditNameView: View {
    @Binding var userName: String
    @Binding var isPresented: Bool
    @State private var tempName: String = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Tu nombre")) {
                    TextField("Nombre", text: $tempName)
                }
            }
            .navigationTitle("Editar nombre")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        isPresented = false
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        userName = tempName
                        isPresented = false
                    }
                    .disabled(tempName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                tempName = userName
            }
        }
    }
}
