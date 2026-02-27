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
