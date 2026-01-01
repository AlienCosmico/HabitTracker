import Foundation

enum FrequencyType: String, Codable {
    case daily
    case weekly
    case custom
}

struct Habit: Codable, Identifiable {
    let id: Int
    let userId: Int
    let name: String
    let description: String?
    let frequency: FrequencyType
    let color: String
    let icon: String
    let createdAt: String  // Cambiar a String
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case name, description, frequency, color, icon
        case createdAt = "created_at"
    }
    
    var createdDate: Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: createdAt)
    }
}

struct HabitCreate: Codable {
    let name: String
    let description: String?
    let frequency: FrequencyType
    let color: String
    let icon: String
}

struct HabitUpdate: Codable {
    let name: String?
    let description: String?
    let frequency: FrequencyType?
    let color: String?
    let icon: String?
}
