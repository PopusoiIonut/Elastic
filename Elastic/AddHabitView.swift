import SwiftUI
import SwiftData

struct AddHabitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var minimal = ""
    @State private var standard = ""
    @State private var extra = ""
    @State private var icon = "star.fill"
    @State private var energyRequirement = 2
    
    let icons = ["figure.walk", "book.fill", "pencil", "cup.and.saucer.fill", "brain.head.profile", "heart.fill", "leaf.fill", "sparkles"]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#0F172A").ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        SectionCard(title: "The Vision") {
                            VStack(spacing: 16) {
                                GlassTextField("Habit Title (e.g., Morning Movement)", text: $title)
                                
                                HStack {
                                    Text("Pick an Icon").font(.subheadline).foregroundStyle(.secondary)
                                    Spacer()
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 12) {
                                            ForEach(icons, id: \.self) { iconName in
                                                Button {
                                                    icon = iconName
                                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                                } label: {
                                                    Image(systemName: iconName)
                                                        .font(.title3)
                                                        .padding(10)
                                                        .background(icon == iconName ? Color.blue.opacity(0.2) : Color.white.opacity(0.05))
                                                        .foregroundStyle(icon == iconName ? .blue : .secondary)
                                                        .clipShape(Circle())
                                                        .overlay(Circle().stroke(icon == iconName ? Color.blue : Color.clear, lineWidth: 1))
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        
                        SectionCard(title: "Typical Energy required") {
                            Picker("Difficulty", selection: $energyRequirement) {
                                Text("Low").tag(1)
                                Text("Medium").tag(2)
                                Text("High").tag(3)
                            }
                            .pickerStyle(.segmented)
                        }
                        
                        SectionCard(title: "The Levels") {
                            VStack(spacing: 20) {
                                LevelInputRow(label: "Seed", icon: "leaf.fill", color: .blue, description: "The 2-minute version.", text: $minimal)
                                LevelInputRow(label: "Sprout", icon: "🌱", color: .green, description: "The standard goal.", text: $standard)
                                LevelInputRow(label: "Bloom", icon: "sparkles", color: .purple, description: "The 'extra energy' version.", text: $extra)
                            }
                        }
                        
                        Text("By defining a low bar (Seed), you'll never lose momentum.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.top, 8)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.secondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        save()
                    }
                    .font(.headline)
                    .foregroundStyle(.blue)
                    .disabled(title.isEmpty || minimal.isEmpty || standard.isEmpty || extra.isEmpty)
                }
            }
        }
    }
    
    private func save() {
        let habit = Habit(title: title, icon: icon, minimal: minimal, standard: standard, extra: extra, energyRequirement: energyRequirement)
        modelContext.insert(habit)
        dismiss()
    }
}

struct SectionCard<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title.uppercased())
                .font(.caption2.bold())
                .foregroundStyle(.secondary)
            
            VStack {
                content
            }
            .padding(16)
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.05), lineWidth: 1)
            )
        }
    }
}

struct GlassTextField: View {
    let placeholder: String
    @Binding var text: String
    
    init(_ placeholder: String, text: Binding<String>) {
        self.placeholder = placeholder
        self._text = text
    }
    
    var body: some View {
        TextField(placeholder, text: $text)
            .padding(12)
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
    }
}

struct LevelInputRow: View {
    let label: String
    let icon: String
    let color: Color
    let description: String
    @Binding var text: String
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(color.opacity(0.1)).frame(width: 32, height: 32)
                if icon.count > 1 { // SF Symbol
                    Image(systemName: icon).font(.caption).foregroundStyle(color)
                } else { // Emoji
                    Text(icon).font(.caption)
                }
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.caption.bold()).foregroundStyle(color)
                TextField(description, text: $text)
                    .font(.subheadline)
            }
        }
    }
}

#Preview {
    AddHabitView()
}
