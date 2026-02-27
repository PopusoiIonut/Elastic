import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var habits: [Habit]
    @State private var showingReward = false
    @State private var currentReward: DopamineEngine.Reward?
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 30) {
                        headerSection
                        
                        if habits.isEmpty {
                            emptyState
                        } else {
                            ForEach(habits) { habit in
                                HabitCard(habit: habit, onComplete: handleCompletion)
                            }
                        }
                    }
                    .padding()
                }
                
                if showingReward, let reward = currentReward {
                    RewardOverlay(reward: reward)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                withAnimation { showingReward = false }
                            }
                        }
                }
            }
            .navigationTitle("Elastic")
            .toolbar {
                Button(action: addSampleHabit) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.blue)
                }
            }
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Focus on the floor,")
                .font(.title2)
                .foregroundStyle(.secondary)
            Text("Not the ceiling.")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
        }
    }
    
    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Habits Yet", systemImage: "seedling.fill")
                .foregroundStyle(.blue)
        } description: {
            Text("Start with something so small it's impossible to fail.")
        }
        .foregroundStyle(.secondary)
    }
    
    private func handleCompletion(_ habit: Habit, intensity: habitIntensity) {
        habit.lastCompletedDate = Date()
        habit.streakCount += 1
        
        let reward = DopamineEngine.shared.processCompletion(habit: habit, intensity: intensity)
        self.currentReward = reward
        withAnimation(.spring()) {
            showingReward = true
        }
    }
    
    private func addSampleHabit() {
        let h = Habit(title: "Morning Movement", icon: "figure.walk", 
                      minimal: "3 deep breaths", 
                      standard: "10 min walk", 
                      extra: "30 min gym session")
        modelContext.insert(h)
    }
}

struct HabitCard: View {
    let habit: Habit
    var onComplete: (Habit, habitIntensity) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: habit.icon)
                    .font(.title2)
                    .foregroundStyle(.blue)
                Text(habit.title)
                    .font(.headline)
                Spacer()
                if habit.isStreakActive {
                    Text("\(habit.streakCount) 🔥")
                        .font(.caption.bold())
                        .padding(6)
                        .background(.orange.opacity(0.2))
                        .clipShape(Capsule())
                }
            }
            
            if habit.isCompletedToday {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    Text("Done for today. Great work.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 8)
            } else {
                HStack(spacing: 12) {
                    IntensityButton(label: "Seed", description: habit.minimalDescription, color: .blue) {
                        onComplete(habit, .minimal)
                    }
                    IntensityButton(label: "Sprout", description: habit.standardDescription, color: .green) {
                        onComplete(habit, .standard)
                    }
                    IntensityButton(label: "Bloom", description: habit.extraDescription, color: .purple) {
                        onComplete(habit, .extra)
                    }
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
}

struct IntensityButton: View {
    let label: String
    let description: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(label).font(.caption.bold())
                Text(description).font(.system(size: 8))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(color.opacity(0.1))
            .foregroundStyle(color)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

struct RewardOverlay: View {
    let reward: DopamineEngine.Reward
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "sparkles")
                .font(.system(size: 60))
                .foregroundStyle(.yellow)
            Text(reward.message)
                .font(.title3.bold())
                .multilineTextAlignment(.center)
            Text("+\(reward.score) Focus Points")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(40)
        .background(.ultraThinMaterial)
        .cornerRadius(30)
        .transition(.scale.combined(with: .opacity))
    }
}
