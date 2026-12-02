import SwiftUI
import SwiftData

struct NotesHomeView: View {
    var body: some View {
        HabitsView()
    }
}

#Preview("Habits") {
    NotesHomeView()
        .modelContainer(for: [Note.self], inMemory: true)
}
