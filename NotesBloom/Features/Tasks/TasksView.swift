import SwiftUI
import SwiftData

struct TasksView: View {
    @Query(sort: \Note.createdAt, order: .reverse) private var notes: [Note]

    private var tasks: [Note] {
        notes.filter { $0.repeatsDaily != true }
    }

    var body: some View {
        TaskListView(
            tasks: tasks,
            addButtonTitle: "Add a task",
            emptyTitle: "Your tasks will show up here.",
            emptySubtitle: "Add a task to get started.",
            emptySymbol: "checklist",
            isHabitList: false
        )
    }
}
