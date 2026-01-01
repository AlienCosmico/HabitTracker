import SwiftUI

struct CreateHabitView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var habitViewModel: HabitViewModel
    
    @State private var name = ""
    @State private var description = ""
    @State private var frequency: FrequencyType = .daily
    @State private var selectedColor = "#007AFF"
    @State private var selectedIcon = "⭐"
    
    let colors = ["#007AFF", "#FF3B30", "#34C759", "#FF9500", "#AF52DE", "#FF2D55"]
    let icons = ["⭐", "💪", "📚", "🏃", "🧘", "💧", "🎯", "✅", "🔥", "💤"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Información")) {
                    TextField("Nombre del hábito", text: $name)
                    TextField("Descripción (opcional)", text: $description)
                    
                    Picker("Frecuencia", selection: $frequency) {
                        Text("Diario").tag(FrequencyType.daily)
                        Text("Semanal").tag(FrequencyType.weekly)
                    }
                }
                
                Section(header: Text("Personalización")) {
                    // Color picker
                    VStack(alignment: .leading) {
                        Text("Color")
                            .font(.subheadline)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(colors, id: \.self) { color in
                                    Circle()
                                        .fill(Color(hex: color) ?? .blue)
                                        .frame(width: 40, height: 40)
                                        .overlay(
                                            Circle()
                                                .stroke(Color.primary, lineWidth: selectedColor == color ? 3 : 0)
                                        )
                                        .onTapGesture {
                                            selectedColor = color
                                        }
                                }
                            }
                        }
                    }
                    
                    // Icon picker
                    VStack(alignment: .leading) {
                        Text("Icono")
                            .font(.subheadline)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(icons, id: \.self) { icon in
                                    Text(icon)
                                        .font(.largeTitle)
                                        .frame(width: 50, height: 50)
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(selectedIcon == icon ? Color.blue.opacity(0.2) : Color.clear)
                                        )
                                        .onTapGesture {
                                            selectedIcon = icon
                                        }
                                }
                            }
                        }
                    }
                }
                
                Section {
                    Button(action: {
                        Task {
                            await habitViewModel.createHabit(
                                name: name,
                                description: description.isEmpty ? nil : description,
                                frequency: frequency,
                                color: selectedColor,
                                icon: selectedIcon
                            )
                            dismiss()
                        }
                    }) {
                        HStack {
                            Spacer()
                            Text("Crear Hábito")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                    .disabled(name.isEmpty || habitViewModel.isLoading)
                }
            }
            .navigationTitle("Nuevo Hábito")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
        }
    }
}
