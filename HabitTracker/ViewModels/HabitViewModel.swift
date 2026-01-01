import Foundation
import Combine

@MainActor
class HabitViewModel: ObservableObject {
    @Published var habits: [Habit] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func fetchHabits() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedHabits: [Habit] = try await APIService.shared.request(
                endpoint: APIConstants.Habits.base,
                method: "GET"
            )
            habits = fetchedHabits
        } catch let error as APIError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func createHabit(name: String, description: String?, frequency: FrequencyType, color: String, icon: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let newHabit = HabitCreate(
                name: name,
                description: description,
                frequency: frequency,
                color: color,
                icon: icon
            )
            
            let habit: Habit = try await APIService.shared.request(
                endpoint: APIConstants.Habits.base,
                method: "POST",
                body: newHabit
            )
            
            habits.append(habit)
        } catch let error as APIError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func deleteHabit(_ habit: Habit) async {
        do {
            try await APIService.shared.requestNoResponse(
                endpoint: APIConstants.Habits.detail(habit.id),
                method: "DELETE"
            )
            
            habits.removeAll { $0.id == habit.id }
        } catch let error as APIError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func toggleHabitToday(_ habitId: Int) async {
        do {
            let _: HabitLog = try await APIService.shared.request(
                endpoint: APIConstants.Logs.toggle(habitId),
                method: "POST"
            )
            
            // Refrescar la lista
            await fetchHabits()
        } catch let error as APIError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
