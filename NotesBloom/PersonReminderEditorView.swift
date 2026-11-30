import SwiftUI
import SwiftData
import UserNotifications

struct PersonReminderEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var personName: String
    @State private var title: String
    @State private var details: String
    @State private var hasDate: Bool
    @State private var eventDate: Date
    @State private var repeatsYearly: Bool
    @State private var sendsNotification: Bool

    private let reminder: PersonReminder?

    init(reminder: PersonReminder? = nil) {
        self.reminder = reminder
        _personName = State(initialValue: reminder?.personName ?? "")
        _title = State(initialValue: reminder?.title ?? "")
        _details = State(initialValue: reminder?.details ?? "")
        _hasDate = State(initialValue: reminder?.eventDate != nil)
        _eventDate = State(initialValue: reminder?.eventDate ?? .now)
        _repeatsYearly = State(initialValue: reminder?.repeatsYearly ?? false)
        _sendsNotification = State(initialValue: reminder?.sendsNotification ?? false)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Person", text: $personName)
                        .textContentType(.name)
                    TextField("What should you remember?", text: $title)
                        .font(.system(.title3, design: .rounded))
                    TextEditor(text: $details)
                        .frame(minHeight: 130)
                        .overlay(alignment: .topLeading) {
                            if details.isEmpty {
                                Text("Details, gift ideas, favorite things…")
                                    .foregroundStyle(.secondary)
                                    .padding(.top, 8)
                                    .padding(.leading, 5)
                                    .allowsHitTesting(false)
                            }
                        }
                }

                Section {
                    Toggle("Add a date", isOn: $hasDate)
                    if hasDate {
                        DatePicker("Date", selection: $eventDate, displayedComponents: .date)
                        Toggle("Repeat every year", isOn: $repeatsYearly)
                        Toggle("Remind me", isOn: $sendsNotification)
                        if sendsNotification {
                            DatePicker("Reminder time", selection: $eventDate, displayedComponents: .hourAndMinute)
                        }
                    }
                } footer: {
                    Text(sendsNotification && hasDate ? "The reminder will arrive on this iPhone." : "Add a date for birthdays or other occasions.")
                }
            }
            .navigationTitle(reminder == nil ? "New people reminder" : "Edit reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .fontWeight(.semibold)
                        .disabled(personName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func save() {
        let savedReminder: PersonReminder
        if let reminder {
            savedReminder = reminder
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [reminder.id.uuidString])
        } else {
            savedReminder = PersonReminder()
            context.insert(savedReminder)
        }

        savedReminder.personName = personName.trimmingCharacters(in: .whitespacesAndNewlines)
        savedReminder.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        savedReminder.details = details
        savedReminder.eventDate = hasDate ? eventDate : nil
        savedReminder.repeatsYearly = hasDate && repeatsYearly
        savedReminder.sendsNotification = hasDate && sendsNotification

        if savedReminder.sendsNotification, let date = savedReminder.eventDate {
            scheduleNotification(for: savedReminder, at: date)
        }
        dismiss()
    }

    private func scheduleNotification(for reminder: PersonReminder, at date: Date) {
        let center = UNUserNotificationCenter.current()
        let title = "\(reminder.title) · \(reminder.personName)"
        let body = reminder.details.isEmpty ? "A reminder you saved about \(reminder.personName)." : reminder.details
        let repeatsYearly = reminder.repeatsYearly
        let identifier = reminder.id.uuidString
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body
            content.sound = .default

            let components = Calendar.current.dateComponents(
                repeatsYearly ? [.month, .day, .hour, .minute] : [.year, .month, .day, .hour, .minute],
                from: date
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: repeatsYearly)
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            center.add(request)
        }
    }
}
