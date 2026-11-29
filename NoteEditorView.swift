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
                    TextField("Title", text: $title).font(.system(.title3, design: .serif))
                    TextEditor(text: $bodyText).frame(minHeight: 220).overlay(alignment: .topLeading) {
                        if bodyText.isEmpty { Text("Write whatever’s on your mind…").foregroundStyle(.secondary).padding(.top, 8).padding(.leading, 5).allowsHitTesting(false) }
                    }
                }
                Section {
                    Toggle("Remind me", isOn: $hasReminder)
                    if hasReminder { DatePicker("When", selection: $reminderAt, in: Date.now..., displayedComponents: [.date, .hourAndMinute]) }
                } footer: {
                    Text("Reminders are delivered on this iPhone.")
                }
            }
            .navigationTitle(note == nil ? "New note" : "Edit note")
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
        savedNote.reminderAt = hasReminder ? reminderAt : nil
        if hasReminder { scheduleReminder(for: savedNote) }
        dismiss()
    }

    private func scheduleReminder(for note: Note) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = note.title.isEmpty ? "A note for you" : note.title
            content.body = note.body.isEmpty ? "You saved a reminder in Notes Bloom." : note.body
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderAt), repeats: false)
            let request = UNNotificationRequest(identifier: note.id.uuidString, content: content, trigger: trigger)
            center.add(request)
        }
    }
}
