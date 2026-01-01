import Foundation

struct HabitLog: Codable, Identifiable {
    let id: Int
    let habitId: Int
    let date: Date
    let completed: Bool
    let notes: String?
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case habitId = "habit_id"
        case date, completed, notes
        case createdAt = "created_at"
    }
}

struct HabitLogCreate: Codable {
    let habitId: Int
    let date: Date
    let completed: Bool
    let notes: String?
    
    enum CodingKeys: String, CodingKey {
        case habitId = "habit_id"
        case date, completed, notes
    }
}
