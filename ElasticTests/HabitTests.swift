import XCTest
@testable import Elastic

final class HabitTests: XCTestCase {
    func testStreakGracePeriod() {
        let habit = Habit(title: "Test", icon: "star", minimal: "m", standard: "s", extra: "e")
        
        // Yesterday completion
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        habit.lastCompletedDate = yesterday
        
        XCTAssertTrue(habit.isStreakActive, "Streak should be active within 1 day grace period")
        
        // 2 days ago completion
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: Date())!
        habit.lastCompletedDate = twoDaysAgo
        
        XCTAssertFalse(habit.isStreakActive, "Streak should break after 1 day missed")
    }
}
