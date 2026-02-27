import SwiftUI
import SwiftData

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var habits: [Habit]
    @State private var showingReward = false
    @State private var currentReward: DopamineEngine.Reward?
    @State private var showingAddHabit = false
    @State private var showingEnergyCheckin = false
    @State private var showingDopamineSpin = false
    @AppStorage("userEnergyLevel") private var energyLevel = 2 
    @AppStorage("totalFocusPoints") private var totalFocusPoints = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Unique Gradient Background
                LinearGradient(colors: [Color(hex: "#0F172A"), Color(hex: "#1E293B")], 
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                
                // Aesthetic Orbs (Unique touch)
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 300, height: 300)
                    .blur(radius: 80)
                    .offset(x: -150, y: -200)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 32) {
                        headerSection
                        
                        if habits.isEmpty {
                            emptyState
                        } else {
                            VStack(spacing: 20) {
                                ForEach(habits) { habit in
                                    HabitCard(habit: habit, 
                                              recommendedIntensity: (energyLevel == 1 ? .minimal : (energyLevel == 3 ? .extra : .standard)),
                                              onComplete: handleCompletion)
                                }
                            }
                        }
                        
                        brandFooter
                    }
                    .padding()
                }
                
                if showingReward, let reward = currentReward {
                    RewardOverlay(reward: reward)
                        .onAppear {
                            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                                withAnimation { showingReward = false }
                            }
                        }
                }
            }
            .navigationTitle("Elastic")
            .preferredColorScheme(.dark)
            .sensoryFeedback(.success, trigger: showingReward)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: { showingEnergyCheckin = true }) {
                        HStack(spacing: 4) {
                            Text(energyLevel == 1 ? "🔋" : (energyLevel == 3 ? "🔋🔋🔋" : "🔋🔋"))
                            Text("Current State").font(.system(size: 10, weight: .bold))
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                    }
                    .accessibilityLabel("Check-in energy level")
                }
                
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button(action: { showingDopamineSpin = true }) {
                        Image(systemName: "dice.fill")
                            .foregroundStyle(.purple)
                            .shadow(color: .purple.opacity(0.5), radius: 5)
                    }
                    .disabled(habits.filter { !$0.isCompletedToday }.isEmpty)
                    .accessibilityLabel("Pick a random habit for me")

                    Button(action: { showingAddHabit = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.blue)
                            .shadow(color: .blue.opacity(0.5), radius: 5)
                    }
                    .accessibilityLabel("Add new habit")
                }
            }
            .sheet(isPresented: $showingAddHabit) {
                AddHabitView()
            }
            .sheet(isPresented: $showingEnergyCheckin) {
                EnergyCheckinView(selectedEnergy: $energyLevel)
                    .presentationDetents([.medium])
            }
            .sheet(isPresented: $showingDopamineSpin) {
                DopamineSpinView(uncompletedHabits: habits.filter { !$0.isCompletedToday })
                    .presentationDetents([.medium])
            }
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Focus on the floor,")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                    Text("Not the ceiling.")
                        .font(.system(size: 42, weight: .black))
                        .foregroundStyle(
                            LinearGradient(colors: [.white, .white.opacity(0.8)], 
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                }
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(totalFocusPoints)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(.blue)
                    Text("POINTS")
                        .font(.system(size: 10, weight: .black))
                        .foregroundStyle(.blue.opacity(0.5))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.blue.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
    }
    
    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Habits Yet", systemImage: "seedling.fill")
                .foregroundStyle(.blue)
        } description: {
            Text("Start with something so small it's impossible to fail.")
        } actions: {
            Button("Plant a Seed") {
                showingAddHabit = true
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
        }
        .foregroundStyle(.secondary)
    }
    
    private var brandFooter: some View {
        VStack(spacing: 8) {
            Text("Built for the brilliant ADHD brain.")
                .font(.caption)
                .foregroundStyle(.secondary.opacity(0.5))
            
            Text("BITFORGE LABS 2026")
                .font(.system(size: 10, weight: .black))
                .foregroundStyle(.blue.opacity(0.3))
                .tracking(2)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
        .padding(.bottom, 20)
    }
    
    private func handleCompletion(_ habit: Habit, intensity: habitIntensity) {
        habit.lastCompletedDate = Date()
        habit.streakCount += 1
        
        let reward = DopamineEngine.shared.processCompletion(habit: habit, intensity: intensity)
        self.currentReward = reward
        self.totalFocusPoints += reward.score
        withAnimation(.spring()) {
            showingReward = true
        }
    }
}

struct HabitCard: View {
    let habit: Habit
    var recommendedIntensity: habitIntensity
    var onComplete: (Habit, habitIntensity) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: habit.icon)
                        .font(.title3)
                        .foregroundStyle(.blue)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.title)
                        .font(.headline)
                        .foregroundStyle(.white)
                    
                    if habit.isStreakActive {
                        HStack(spacing: 4) {
                            Text("\(habit.streakCount)")
                            Image(systemName: "flame.fill")
                                .foregroundStyle(.orange)
                            Text("day streak").font(.caption2)
                        }
                        .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
            }
            
            if habit.isCompletedToday {
                HStack(spacing: 12) {
                    ZStack {
                        Circle().fill(.green.opacity(0.1)).frame(width: 32, height: 32)
                        Image(systemName: "checkmark").font(.caption.bold()).foregroundStyle(.green)
                    }
                    Text("Baseline met. No pressure for more.")
                        .font(.subheadline)
                        .italic()
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    if recommendedIntensity != .standard {
                        Text(recommendedIntensity == .minimal ? "Recommended: Just the floor today." : "Recommended: You've got this!")
                            .font(.caption2.bold())
                            .foregroundStyle(recommendedIntensity == .minimal ? .blue : .purple)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background((recommendedIntensity == .minimal ? Color.blue : Color.purple).opacity(0.1))
                            .clipShape(Capsule())
                    }
                    
                    HStack(spacing: 10) {
                        IntensityButton(label: "Seed", description: habit.minimalDescription, color: .blue, isRecommended: recommendedIntensity == .minimal) {
                            onComplete(habit, .minimal)
                        }
                        IntensityButton(label: "Sprout", description: habit.standardDescription, color: .green, isRecommended: recommendedIntensity == .standard) {
                            onComplete(habit, .standard)
                        }
                        IntensityButton(label: "Bloom", description: habit.extraDescription, color: .purple, isRecommended: recommendedIntensity == .extra) {
                            onComplete(habit, .extra)
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(.ultraThinMaterial)
        .cornerRadius(24)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 10)
    }
}

struct IntensityButton: View {
    let label: String
    let description: String
    let color: Color
    let isRecommended: Bool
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
            .background(isRecommended ? color.opacity(0.3) : color.opacity(0.1))
            .foregroundStyle(color)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isRecommended ? color : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

struct RewardOverlay: View {
    let reward: DopamineEngine.Reward
    @State private var animate = false
    
    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                ForEach(0..<6) { i in
                    Image(systemName: "sparkles")
                        .font(.system(size: CGFloat.random(in: 20...40)))
                        .foregroundStyle(.yellow)
                        .offset(x: animate ? CGFloat.random(in: -100...100) : 0, 
                                y: animate ? CGFloat.random(in: -100...100) : 0)
                        .opacity(animate ? 0 : 1)
                        .scaleEffect(animate ? 0.5 : 1)
                }
                
                Image(systemName: "sparkles")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom)
                    )
                    .scaleEffect(animate ? 1.1 : 1.0)
            }
            
            VStack(spacing: 8) {
                Text(reward.message)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                
                Text("+\(reward.score) Focus Points")
                    .font(.headline)
                    .foregroundStyle(.blue.opacity(0.8))
            }
        }
        .padding(40)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 32))
        .overlay(
            RoundedRectangle(cornerRadius: 32)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.4), radius: 20)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}
