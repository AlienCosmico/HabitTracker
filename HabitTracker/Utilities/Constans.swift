import Foundation

struct APIConstants {
    // Cambiar automáticamente entre desarrollo y producción
    #if DEBUG
    static let baseURL = "http://127.0.0.1:8000"  // Desarrollo local
    #else
    static let baseURL = "https://habit-tracker-nmz3.onrender.com"  // Producción
    #endif
   
    static let apiVersion = "/api/v1"
    
    static var fullBaseURL: String {
        return baseURL + apiVersion
    }
    
    // Endpoints
    struct Auth {
        static let register = "/auth/register"
        static let login = "/auth/login"
        static let me = "/auth/me"
    }
    
    struct Habits {
        static let base = "/habits/"
        static func detail(_ id: Int) -> String { "/habits/\(id)/" }
    }
    
    struct Logs {
        static let base = "/logs/"
        static func toggle(_ habitId: Int) -> String { "/logs/toggle/\(habitId)/" }
        static func byHabit(_ habitId: Int) -> String { "/logs/habit/\(habitId)/" }
    }
    
    struct Statistics {
        static let overview = "/statistics/overview/"
        static func habit(_ id: Int) -> String { "/statistics/habit/\(id)/" }
    }
}
