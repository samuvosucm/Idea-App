import SwiftUI
import SwiftData

struct NotesHomeView: View {
    var body: some View {
        TabView {
            HabitsView()
                .tabItem { Label("Habits", systemImage: "repeat") }

            TasksView()
                .tabItem { Label("Tasks", systemImage: "checklist") }

            PeopleView()
                .tabItem { Label("People", systemImage: "person.2") }

            MoreView()
                .tabItem { Label("More", systemImage: "ellipsis") }
        }
        .tint(AppTheme.ink)
    }
}

#Preview("Tasks and habits") {
    NotesHomeView()
        .modelContainer(for: [Note.self, PersonReminder.self], inMemory: true)
}
