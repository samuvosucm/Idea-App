import SwiftUI
import SwiftData

@main
struct NotesBloomApp: App {
    var body: some Scene {
        WindowGroup {
            NotesHomeView()
        }
        .modelContainer(for: [Note.self, PersonReminder.self])
    }
}
