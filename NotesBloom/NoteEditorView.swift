import SwiftUI
import SwiftData
import UserNotifications

struct NoteEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var title: String
    @State private var bodyText: String
    @State private var hasReminder: Bool
    @State private var reminderAt: Date
    private let note: Note?
    private let startsAsDailyHabit: Bool

    private var repeatsDaily: Bool {
        note?.repeatsDaily ?? startsAsDailyHabit
    }

    init(note: Note? = nil, startsAsDailyHabit: Bool = false) {
        self.note = note
        self.startsAsDailyHabit = startsAsDailyHabit
        _title = State(initialValue: note?.title ?? "")
        _bodyText = State(initialValue: note?.body ?? "")
        _hasReminder = State(initialValue: note?.reminderAt != nil)
        _reminderAt = State(initialValue: note?.reminderAt ?? Calendar.current.date(byAdding: .day, value: 7, to: .now)!)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("What needs to get done?", text: $title).font(.system(.title3, design: .rounded))
                    TextEditor(text: $bodyText).frame(minHeight: 220).overlay(alignment: .topLeading) {
                        if bodyText.isEmpty { Text("Add details (optional)").foregroundStyle(.secondary).padding(.top, 8).padding(.leading, 5).allowsHitTesting(false) }
                    }
                }
                Section {
                    Toggle("Remind me", isOn: $hasReminder)
                    if hasReminder {
                        if repeatsDaily {
                            DatePicker("Time", selection: $reminderAt, displayedComponents: [.hourAndMinute])
                        } else {
                            DatePicker("When", selection: $reminderAt, in: Date.now..., displayedComponents: [.date, .hourAndMinute])
                        }
                    }
                } footer: {
                    Text(repeatsDaily && hasReminder ? "This task and its reminder repeat every day on this iPhone." : "Reminders are delivered on this iPhone.")
                }
            }
            .navigationTitle(note == nil ? "New task" : "Edit task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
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
        savedNote.taskDate = repeatsDaily ? nil : Calendar.current.startOfDay(for: .now)
        savedNote.reminderAt = hasReminder ? reminderAt : nil
        savedNote.repeatsDaily = repeatsDaily
        if !repeatsDaily { savedNote.lastCompletedAt = nil }
        if hasReminder { scheduleReminder(for: savedNote) }
        dismiss()
    }

    private func scheduleReminder(for note: Note) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = note.title.isEmpty ? "A task reminder" : note.title
            content.body = note.body.isEmpty ? "You saved a task reminder." : note.body
            content.sound = .default
            let components = Calendar.current.dateComponents(repeatsDaily ? [.hour, .minute] : [.year, .month, .day, .hour, .minute], from: reminderAt)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: repeatsDaily)
            let request = UNNotificationRequest(identifier: note.id.uuidString, content: content, trigger: trigger)
            center.add(request)
        }
    }
}

#Preview("Task editor") {
    NoteEditorView()
}
