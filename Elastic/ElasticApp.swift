// 🚀 Elastic ADHD Support App - Initialized February 2026
import SwiftUI
import SwiftData

@main
struct ElasticApp: App {
    var body: some Scene {
        WindowGroup {
            DashboardView()
                .modelContainer(for: Habit.self)
        }
    }
}
