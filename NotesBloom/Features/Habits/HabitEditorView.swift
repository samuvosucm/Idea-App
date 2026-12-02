import SwiftUI
import SwiftData
import UserNotifications

struct HabitEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var title: String
    @State private var bodyText: String
    @State private var hasReminder: Bool
    @State private var reminderAt: Date
    private let note: Note?

    init(note: Note? = nil) {
        self.note = note
        _title = State(initialValue: note?.title ?? "")
        _bodyText = State(initialValue: note?.body ?? "")
        _hasReminder = State(initialValue: note?.reminderAt != nil)
        _reminderAt = State(initialValue: note?.reminderAt ?? Calendar.current.date(byAdding: .day, value: 7, to: .now)!)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Habit name", text: $title).font(.system(.title3, design: .rounded))
                    TextEditor(text: $bodyText).frame(minHeight: 220).overlay(alignment: .topLeading) {
                        if bodyText.isEmpty { Text("Add details (optional)").foregroundStyle(.secondary).padding(.top, 8).padding(.leading, 5).allowsHitTesting(false) }
                    }
                }
                Section {
                    Toggle("Remind me", isOn: $hasReminder)
                    if hasReminder {
                        DatePicker("Time", selection: $reminderAt, displayedComponents: [.hourAndMinute])
                    }
                } footer: {
                    Text(hasReminder ? "This habit and its reminder repeat every day on this iPhone." : "Reminders are delivered on this iPhone.")
                }
            }
            .navigationTitle(note == nil ? "New habit" : "Edit habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Save") { save() }.fontWeight(.semibold) }
            }
        }
    }

    private func save() {
        let savedNote: Note
        if let note {
            savedNote = note
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [note.id.uuidString])
        } else {
            savedNote = Note()
            context.insert(savedNote)
        }
        savedNote.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        savedNote.body = bodyText
        savedNote.taskDate = nil
        savedNote.reminderAt = hasReminder ? reminderAt : nil
        savedNote.repeatsDaily = true
        if hasReminder { scheduleReminder(for: savedNote) }
        dismiss()
    }

    private func scheduleReminder(for note: Note) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = note.title.isEmpty ? "A habit reminder" : note.title
            content.body = note.body.isEmpty ? "You saved a habit reminder." : note.body
            content.sound = .default
            let components = Calendar.current.dateComponents([.hour, .minute], from: reminderAt)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(identifier: note.id.uuidString, content: content, trigger: trigger)
            center.add(request)
        }
    }
}

#Preview("Habit editor") {
    HabitEditorView()
}
