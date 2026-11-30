import SwiftUI
import SwiftData

struct HabitsView: View {
    @Query(sort: \Note.createdAt, order: .reverse) private var notes: [Note]

    private var habits: [Note] {
        notes.filter { $0.repeatsDaily == true }
    }

    var body: some View {
        TaskListView(
            tasks: habits,
            addButtonTitle: "Add a habit",
            emptyTitle: "Your daily habits will show up here.",
            emptySubtitle: "Add a habit to get started.",
            emptySymbol: "repeat",
            isHabitList: true
        )
    }
}
