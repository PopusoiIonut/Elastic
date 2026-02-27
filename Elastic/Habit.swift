import Foundation
import SwiftData

enum habitIntensity: String, Codable, CaseIterable {
    case minimal = "Seed"    // 2-min version
    case standard = "Sprout" // Normal
    case extra = "Bloom"    // High energy
}

@Model
final class Habit {
    var id: UUID
    var title: String
    var icon: String
    
    // Elastic definitions
    var minimalDescription: String
    var standardDescription: String
    var extraDescription: String
    
    var streakCount: Int
    var lastCompletedDate: Date?
    var completionHistory: [Date: habitIntensity]
    var energyRequirement: Int // 1: Low, 2: Med, 3: High
    
    init(title: String, icon: String, minimal: String, standard: String, extra: String, energyRequirement: Int = 2) {
        self.id = UUID()
        self.title = title
        self.icon = icon
        self.minimalDescription = minimal
        self.standardDescription = standard
        self.extraDescription = extra
        self.streakCount = 0
        self.completionHistory = [:]
        self.energyRequirement = energyRequirement
    }
    
    var isCompletedToday: Bool {
        guard let lastDate = lastCompletedDate else { return false }
        return Calendar.current.isDateInToday(lastDate)
    }
    
    // ADHD logic: A 'Grace Period' for streaks
    var isStreakActive: Bool {
        guard let lastDate = lastCompletedDate else { return false }
        let diff = Calendar.current.dateComponents([.day], from: lastDate, to: Date()).day ?? 0
        return diff <= 1 // Allow one missed day (The "Elastic" grace)
    }
}
