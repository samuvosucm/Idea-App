import SwiftUI
import SwiftData

@main
struct HabitsApp: App {
    var body: some Scene {
        WindowGroup {
            HabitsHomeView()
        }
        .modelContainer(for: [YesNoHabit.self, MinutesHabit.self, HabitLog.self])
    }
}
