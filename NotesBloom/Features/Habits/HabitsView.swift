import SwiftUI
import SwiftData

struct HabitsView: View {
    @Query(sort: \YesNoHabit.createdAt, order: .forward) private var yesNoHabits: [YesNoHabit]
    @Query(sort: \MinutesHabit.createdAt, order: .forward) private var minutesHabits: [MinutesHabit]
    @Query private var logs: [HabitLog]

    private var habits: [HabitReference] {
        let yesNo: [HabitReference] = yesNoHabits.map { HabitReference(habit: $0) }
        let minutes: [HabitReference] = minutesHabits.map { HabitReference(habit: $0) }
        return (yesNo + minutes).sorted { $0.habit.createdAt < $1.habit.createdAt }
    }

    var body: some View {
        HabitListView(
            habits: habits,
            logs: logs,
            emptyTitle: "Your daily habits will show up here.",
            emptySubtitle: "Add a habit to get started.",
            emptySymbol: "repeat"
        )
    }
}

struct HabitConfigurationView: View {
    @Environment(\.dismiss) private var dismiss
    let onAddHabit: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Habits") {
                    Button(action: onAddHabit) {
                        Label("Add a habit", systemImage: "plus.circle")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.cream)
            .navigationTitle("Configuration")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .tint(AppTheme.ink)
    }
}
