import SwiftUI

struct ContentView: View {
    @State private var testResult: String = "Presiona el botón para probar"
    @State private var isLoading: Bool = false
    @State private var lastRegisteredEmail: String = ""
    @State private var lastRegisteredPassword: String = ""
    @State private var hasToken: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Prueba de API")
                .font(.title)
                .padding()
            
            // Indicador de token
            HStack {
                Circle()
                    .fill(hasToken ? Color.green : Color.red)
                    .frame(width: 10, height: 10)
                Text(hasToken ? "Token guardado" : "Sin token")
                    .font(.caption)
            }
            
            Text(testResult)
                .padding()
                .multilineTextAlignment(.center)
                .font(.system(size: 14))
            
            if isLoading {
                ProgressView()
            }
            
            Button("1. Probar Health Endpoint") {
                testHealthEndpoint()
            }
            .buttonStyle(.borderedProminent)
            .disabled(isLoading)
            
            Button("2. Registrar Usuario") {
                testRegisterUser()
            }
            .buttonStyle(.bordered)
            .disabled(isLoading)
            
            Button("3. Login") {
                testLogin()
            }
            .buttonStyle(.bordered)
            .disabled(isLoading || lastRegisteredEmail.isEmpty)
            
            Button("4. Obtener Hábitos") {
                testGetHabits()
            }
            .buttonStyle(.bordered)
            .disabled(isLoading)
            
            Button("🔍 Ver Token") {
                showToken()
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)
        }
        .padding()
        .onAppear {
            checkToken()
        }
    }
    
    func checkToken() {
        if let token = UserDefaults.standard.string(forKey: "auth_token"), !token.isEmpty {
            hasToken = true
        } else {
            hasToken = false
        }
    }
    
    func showToken() {
        if let token = UserDefaults.standard.string(forKey: "auth_token") {
            testResult = "🔑 Token guardado:\n\(token.prefix(50))..."
        } else {
            testResult = "❌ No hay token guardado"
        }
    }
    
    // MARK: - Test Functions
    
    func testHealthEndpoint() {
        isLoading = true
        testResult = "Probando conexión..."
        
        Task {
            do {
                guard let url = URL(string: "http://localhost:8000/health") else {
                    await MainActor.run {
                        testResult = "❌ URL inválida"
                        isLoading = false
                    }
                    return
                }
                
                let (data, response) = try await URLSession.shared.data(from: url)
                
                if let httpResponse = response as? HTTPURLResponse {
                    if httpResponse.statusCode == 200 {
                        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                           let status = json["status"] as? String {
                            await MainActor.run {
                                testResult = "✅ Conexión exitosa!\nStatus: \(status)\n\n➡️ Ahora presiona: 2. Registrar Usuario"
                                isLoading = false
                            }
                        }
                    } else {
                        await MainActor.run {
                            testResult = "❌ Error: Status code \(httpResponse.statusCode)"
                            isLoading = false
                        }
                    }
                }
            } catch {
                await MainActor.run {
                    testResult = "❌ Error: \(error.localizedDescription)"
                    isLoading = false
                }
            }
        }
    }
    
    func testRegisterUser() {
        isLoading = true
        testResult = "Registrando usuario..."
        
        Task {
            do {
                let randomNum = Int.random(in: 1000...9999)
                let email = "test\(randomNum)@example.com"
                let password = "SecurePass123!"
                
                let newUser = UserCreate(
                    email: email,
                    username: "testuser\(randomNum)",
                    password: password
                )
                
                let user: User = try await APIService.shared.request(
                    endpoint: APIConstants.Auth.register,
                    method: "POST",
                    body: newUser,
                    requiresAuth: false
                )
                
                await MainActor.run {
                    // Guardar credenciales para login
                    lastRegisteredEmail = email
                    lastRegisteredPassword = password
                    
                    testResult = "✅ Usuario registrado!\n" +
                                "Email: \(user.email)\n" +
                                "Username: \(user.username)\n\n" +
                                "➡️ Ahora presiona: 3. Login"
                    isLoading = false
                }
            } catch let error as APIError {
                await MainActor.run {
                    testResult = "❌ Error: \(error.localizedDescription)"
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    testResult = "❌ Error: \(error.localizedDescription)"
                    isLoading = false
                }
            }
        }
    }
    
    func testLogin() {
        isLoading = true
        testResult = "Iniciando sesión con:\n\(lastRegisteredEmail)..."
        
        Task {
            do {
                let credentials = UserLogin(
                    email: lastRegisteredEmail,
                    password: lastRegisteredPassword
                )
                
                print("📤 Login request with email: \(lastRegisteredEmail)")
                
                let tokenResponse: TokenResponse = try await APIService.shared.request(
                    endpoint: APIConstants.Auth.login,
                    method: "POST",
                    body: credentials,
                    requiresAuth: false
                )
                
                print("📥 Token received: \(tokenResponse.accessToken.prefix(20))...")
                
                // Guardar el token
                UserDefaults.standard.set(tokenResponse.accessToken, forKey: "auth_token")
                UserDefaults.standard.synchronize()
                
                // Verificar que se guardó
                let savedToken = UserDefaults.standard.string(forKey: "auth_token")
                print("💾 Token saved: \(savedToken != nil)")
                
                await MainActor.run {
                    hasToken = true
                    testResult = "✅ Login exitoso!\n" +
                                "Token guardado: \(tokenResponse.accessToken.prefix(20))...\n" +
                                "Email: \(lastRegisteredEmail)\n\n" +
                                "➡️ Ahora presiona: 4. Obtener Hábitos"
                    isLoading = false
                }
            } catch let error as APIError {
                await MainActor.run {
                    testResult = "❌ Error: \(error.localizedDescription)\n\n" +
                                "Email usado: \(lastRegisteredEmail)"
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    testResult = "❌ Error: \(error.localizedDescription)"
                    isLoading = false
                }
            }
        }
    }
    
    func testGetHabits() {
        isLoading = true
        
        // Verificar token antes de hacer la petición
        let token = UserDefaults.standard.string(forKey: "auth_token")
        testResult = "Obteniendo hábitos...\nToken: \(token != nil ? "✅ Presente" : "❌ Ausente")"
        
        print("🔍 Checking token: \(token?.prefix(20) ?? "nil")")
        
        Task {
            do {
                let habits: [Habit] = try await APIService.shared.request(
                    endpoint: APIConstants.Habits.base,
                    method: "GET"
                )
                
                await MainActor.run {
                    if habits.isEmpty {
                        testResult = "✅ Conexión exitosa!\n" +
                                    "No tienes hábitos aún\n\n" +
                                    "🎉 ¡Todos los endpoints funcionan!"
                    } else {
                        testResult = "✅ Hábitos obtenidos!\nTotal: \(habits.count)\n\n" +
                        habits.map { "• \($0.name)" }.joined(separator: "\n")
                    }
                    isLoading = false
                }
            } catch let error as APIError {
                await MainActor.run {
                    if case .unauthorized = error {
                        testResult = "❌ No autorizado\n" +
                                    "Token presente: \(token != nil)\n\n" +
                                    "Intenta hacer login de nuevo (paso 3)"
                    } else {
                        testResult = "❌ Error: \(error.localizedDescription)"
                    }
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    testResult = "❌ Error: \(error.localizedDescription)"
                    isLoading = false
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
