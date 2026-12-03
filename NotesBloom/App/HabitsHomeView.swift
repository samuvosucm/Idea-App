import SwiftUI

struct HabitsHomeView: View {
    var body: some View {
        HabitsView()
    }
}

#Preview("Habits") {
    HabitsHomeView()
        .modelContainer(for: [YesNoHabit.self, MinutesHabit.self, HabitLog.self], inMemory: true)
}
