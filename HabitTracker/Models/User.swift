import Foundation

struct User: Codable, Identifiable {
    let id: Int
    let email: String
    let username: String
    let createdAt: String  // Cambiar a String temporalmente
    
    enum CodingKeys: String, CodingKey {
        case id, email, username
        case createdAt = "created_at"
    }
    
    // Computed property para convertir a Date si es necesario
    var createdDate: Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: createdAt)
    }
}

struct UserCreate: Codable {
    let email: String
    let username: String
    let password: String
}

struct UserLogin: Codable {
    let email: String
    let password: String
}

struct TokenResponse: Codable {
    let accessToken: String
    let tokenType: String
    
    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
    }
}
