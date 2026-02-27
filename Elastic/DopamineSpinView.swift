import SwiftUI

struct DopamineSpinView: View {
    let uncompletedHabits: [Habit]
    @State private var isSpinning = false
    @State private var selectedHabit: Habit?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            // Unique internal background for the sheet
            LinearGradient(colors: [Color(hex: "#1E293B"), Color(hex: "#0F172A")], 
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                VStack(spacing: 8) {
                    Text("Decision Paralysis?")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    Text("Let fate choose your first move.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(Color.blue.opacity(0.15))
                        .frame(width: 260, height: 260)
                        .blur(radius: 40)
                    
                    Circle()
                        .stroke(
                            AngularGradient(colors: [.blue, .purple, .blue], center: .center),
                            lineWidth: 4
                        )
                        .frame(width: 240, height: 240)
                        .rotationEffect(.degrees(isSpinning ? 360 : 0))
                        .animation(isSpinning ? .linear(duration: 1).repeatForever(autoreverses: false) : .default, value: isSpinning)
                    
                    if let habit = selectedHabit {
                        VStack(spacing: 16) {
                            ZStack {
                                Circle().fill(.blue.opacity(0.1)).frame(width: 80, height: 80)
                                Image(systemName: habit.icon)
                                    .font(.system(size: 40))
                                    .foregroundStyle(.blue)
                            }
                            
                            VStack(spacing: 4) {
                                Text(habit.title)
                                    .font(.title3.bold())
                                    .foregroundStyle(.white)
                                Text("Just the Seed version (5 mins).")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .transition(.asymmetric(insertion: .scale.combined(with: .opacity), removal: .opacity))
                    } else {
                        Image(systemName: "dice.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(
                                LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .shadow(color: .blue.opacity(0.3), radius: 10)
                            .rotationEffect(.degrees(isSpinning ? 1080 : 0))
                            .animation(isSpinning ? .interpolatingSpring(stiffness: 10, damping: 2).repeatForever(autoreverses: false) : .default, value: isSpinning)
                    }
                }
                
                VStack(spacing: 20) {
                    Button {
                        spin()
                    } label: {
                        Text(isSpinning ? "Consulting the Stars..." : (selectedHabit == nil ? "Spin the Wheel" : "Spin Again"))
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                LinearGradient(colors: [.blue, Color(hex: "#3B82F6")], startPoint: .leading, endPoint: .trailing)
                            )
                            .clipShape(Capsule())
                            .shadow(color: .blue.opacity(0.3), radius: 10, y: 5)
                    }
                    .disabled(isSpinning || uncompletedHabits.isEmpty)
                    
                    if selectedHabit != nil {
                        Button("I'll do it.") {
                            dismiss()
                        }
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)
                        .padding(.top, 10)
                    }
                }
                .padding(.horizontal, 40)
            }
        }
    }
    
    private func spin() {
        guard !uncompletedHabits.isEmpty else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        isSpinning = true
        selectedHabit = nil
        
        // Dynamic duration for excitement
        let duration = Double.random(in: 1.5...2.5)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                selectedHabit = uncompletedHabits.randomElement()
                isSpinning = false
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
            }
        }
    }
}
