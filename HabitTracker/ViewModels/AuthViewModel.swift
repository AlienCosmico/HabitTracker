import Foundation
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    init() {
        checkAuthStatus()
    }
    
    func checkAuthStatus() {
        if let token = UserDefaults.standard.string(forKey: "auth_token"), !token.isEmpty {
            isAuthenticated = true
            Task {
                await fetchCurrentUser()
            }
        }
    }
    
    func register(email: String, username: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let newUser = UserCreate(email: email, username: username, password: password)
            let user: User = try await APIService.shared.request(
                endpoint: APIConstants.Auth.register,
                method: "POST",
                body: newUser,
                requiresAuth: false
            )
            
            // Auto-login después del registro
            await login(email: email, password: password)
            
        } catch let error as APIError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func login(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let credentials = UserLogin(email: email, password: password)
            let tokenResponse: TokenResponse = try await APIService.shared.request(
                endpoint: APIConstants.Auth.login,
                method: "POST",
                body: credentials,
                requiresAuth: false
            )
            
            // Guardar token
            UserDefaults.standard.set(tokenResponse.accessToken, forKey: "auth_token")
            isAuthenticated = true
            
            await fetchCurrentUser()
            
        } catch let error as APIError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func fetchCurrentUser() async {
        do {
            let user: User = try await APIService.shared.request(
                endpoint: APIConstants.Auth.me,
                method: "GET"
            )
            currentUser = user
        } catch {
            // Si falla, hacer logout
            logout()
        }
    }
    
    func logout() {
        UserDefaults.standard.removeObject(forKey: "auth_token")
        isAuthenticated = false
        currentUser = nil
    }
}
