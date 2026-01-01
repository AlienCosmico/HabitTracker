import SwiftUI

struct HabitListView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var habitViewModel = HabitViewModel()
    @State private var showingCreateHabit = false
    
    var body: some View {
        NavigationView {
            Group {
                if habitViewModel.isLoading && habitViewModel.habits.isEmpty {
                    ProgressView("Cargando hábitos...")
                } else if habitViewModel.habits.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "checklist")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        
                        Text("No tienes hábitos aún")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Crea tu primer hábito para comenzar")
                            .foregroundColor(.secondary)
                        
                        Button(action: {
                            showingCreateHabit = true
                        }) {
                            Label("Crear Hábito", systemImage: "plus.circle.fill")
                                .font(.headline)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    List {
                        ForEach(habitViewModel.habits) { habit in
                            HabitRow(habit: habit) {
                                Task {
                                    await habitViewModel.toggleHabitToday(habit.id)
                                }
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                let habit = habitViewModel.habits[index]
                                Task {
                                    await habitViewModel.deleteHabit(habit)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Mis Hábitos")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingCreateHabit = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        authViewModel.logout()
                    }) {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .sheet(isPresented: $showingCreateHabit) {
                CreateHabitView(habitViewModel: habitViewModel)
            }
            .task {
                await habitViewModel.fetchHabits()
            }
            .refreshable {
                await habitViewModel.fetchHabits()
            }
        }
    }
}

struct HabitRow: View {
    let habit: Habit
    let onToggle: () -> Void
    
    var body: some View {
        HStack {
            Text(habit.icon)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.name)
                    .font(.headline)
                
                if let description = habit.description {
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Button(action: onToggle) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(Color(hex: habit.color) ?? .blue)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    HabitListView()
        .environmentObject(AuthViewModel())
}
