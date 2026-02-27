import Foundation

class DopamineEngine {
    static let shared = DopamineEngine()
    
    struct Reward: Identifiable {
        let id = UUID()
        let message: String
        let score: Int
    }
    
    func processCompletion(habit: Habit, intensity: habitIntensity) -> Reward {
        // Different rewards for different efforts, but the "Seed" (minimal) is always celebrated.
        let messages: [habitIntensity: [String]] = [
            .minimal: [
                "Huge win! You showed up even when it was hard.",
                "The seed is planted. Consistency over intensity.",
                "You overcame the wall. Respect."
            ],
            .standard: [
                "Growth mode active. Great job.",
                "Solid progress. You're building a monster habit.",
                "Standard perfect. Keep it up."
            ],
            .extra: [
                "God mode! You're crushing it today.",
                "Bloom status! Extraordinary effort.",
                "Absolute powerhouse. Take a bow."
            ]
        ]
        
        let selectedMessage = messages[intensity]?.randomElement() ?? "Done!"
        let score = (intensity == .extra) ? 50 : (intensity == .standard ? 25 : 10)
        
        return Reward(message: selectedMessage, score: score)
    }
    
    /// Logic to 'repair' a streak if the user missed exactly one day.
    func checkStreakRepair(habit: Habit) -> String? {
        guard let lastDate = habit.lastCompletedDate else { return nil }
        let diff = Calendar.current.dateComponents([.day], from: lastDate, to: Date()).day ?? 0
        
        if diff == 1 {
            return "Streak Repair active: You missed yesterday, but showing up today keeps the flame alive! 🔥"
        }
        return nil
    }
}
