import Foundation

struct HabitStatistics: Codable {
    let habitId: Int
    let totalCompletions: Int
    let currentStreak: Int
    let bestStreak: Int
    let completionRate7days: Double
    let completionRate30days: Double
    
    enum CodingKeys: String, CodingKey {
        case habitId = "habit_id"
        case totalCompletions = "total_completions"
        case currentStreak = "current_streak"
        case bestStreak = "best_streak"
        case completionRate7days = "completion_rate_7days"
        case completionRate30days = "completion_rate_30days"
    }
}

struct UserOverview: Codable {
    let totalHabits: Int
    let completedToday: Int
    let pendingToday: Int
    let totalActiveStreaks: Int
    
    enum CodingKeys: String, CodingKey {
        case totalHabits = "total_habits"
        case completedToday = "completed_today"
        case pendingToday = "pending_today"
        case totalActiveStreaks = "total_active_streaks"
    }
}
