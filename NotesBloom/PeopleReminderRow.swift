import SwiftUI

struct PeopleReminderRow: View {
    let reminder: PersonReminder

    var body: some View {
        NavigationLink {
            PersonReminderEditorView(reminder: reminder)
        } label: {
            VStack(alignment: .leading, spacing: 5) {
                Text(reminder.personName.isEmpty ? "Someone" : reminder.personName)
                    .font(.caption.weight(.semibold))
                    .tracking(0.5)
                    .foregroundStyle(AppTheme.ink.opacity(0.5))

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(reminder.title.isEmpty ? "A reminder" : reminder.title)
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(AppTheme.ink)
                    Spacer(minLength: 4)
                    if let eventDate = reminder.eventDate {
                        Text(eventDate.formatted(date: .abbreviated, time: .omitted))
                            .font(.caption)
                            .foregroundStyle(AppTheme.ink.opacity(0.5))
                    }
                }

                if !reminder.details.isEmpty {
                    Text(reminder.details)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.ink.opacity(0.62))
                        .lineLimit(2)
                }

                if reminder.repeatsYearly {
                    Label("Every year", systemImage: "repeat")
                        .font(.caption)
                        .foregroundStyle(AppTheme.ink.opacity(0.48))
                }
            }
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .bottom) {
            Rectangle().fill(AppTheme.ink.opacity(0.08)).frame(height: 1)
        }
    }
}
