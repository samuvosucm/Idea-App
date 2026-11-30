import SwiftUI
import SwiftData

enum AppTheme {
    static let cream = Color(red: 0.98, green: 0.96, blue: 0.92)
    static let ink = Color(red: 0.20, green: 0.23, blue: 0.20)
}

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
