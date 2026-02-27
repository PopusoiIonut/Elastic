import Foundation

class DopamineEngine {
    static let shared = DopamineEngine()
    
    struct Reward: Identifiable {
        let id = UUID()
        let message: String
        let score: Int
    }
    
    func processCompletion(habit: Habit, intensity: habitIntensity) -> Reward {
        let messages: [habitIntensity: [String]] = [
            .minimal: [
                "Respect. You beat the resistance.",
                "Foundation laid. Showing up is 90%.",
                "Baseline protected. You're a pro.",
                "Atomic win. Small is powerful."
            ],
            .standard: [
                "Momentum building. Solid work.",
                "Sprout status: You're growing fast.",
                "Standard excellence. You've got this.",
                "Flow state achieved. Great job."
            ],
            .extra: [
                "God mode! You're unstoppable.",
                "Bloom status! Full potential unlocked.",
                "Absolute powerhouse today.",
                "You're making this look easy. 🚀"
            ]
        ]
        
        let selectedMessage = messages[intensity]?.randomElement() ?? "Done!"
        
        // Dynamic score based on streak and intensity
        let baseScore = (intensity == .extra) ? 50 : (intensity == .standard ? 25 : 10)
        let streakBonus = min(habit.streakCount, 10) // Bonus up to 10 days
        let finalScore = baseScore + streakBonus
        
        return Reward(message: selectedMessage, score: finalScore)
    }
    
    func checkStreakRepair(habit: Habit) -> String? {
        guard let lastDate = habit.lastCompletedDate else { return nil }
        let diff = Calendar.current.dateComponents([.day], from: lastDate, to: Date()).day ?? 0
        
        if diff == 1 {
            return "Elastic Repair active: You missed yesterday, but showing up today kept the flame alive! 🕯️"
        }
        return nil
    }
}
