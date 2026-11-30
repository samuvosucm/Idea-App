import SwiftUI

struct TaskRow: View {
    let note: Note
    let ink: Color
    let completionDate: Date
    let onToggleCompletion: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button(action: onToggleCompletion) {
                Image(systemName: isComplete ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 23, weight: .regular))
                    .foregroundStyle(isComplete ? Color(red: 0.48, green: 0.61, blue: 0.47) : ink.opacity(0.35))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isComplete ? "Mark task incomplete" : "Mark task complete")

            NavigationLink {
                NoteEditorView(note: note)
            } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 7) {
                            Text(note.title.isEmpty ? "Untitled task" : note.title)
                                .font(.system(.headline, design: .rounded))
                                .foregroundStyle(ink.opacity(isComplete ? 0.45 : 1))
                                .strikethrough(isComplete)
                            if note.repeatsDaily == true {
                                Label("Every day", systemImage: "repeat")
                                    .font(.caption).foregroundStyle(ink.opacity(0.48))
                                    .fixedSize()
                            }
                        }
                        if let reminder = note.reminderAt {
                            Label(reminder.formatted(date: .abbreviated, time: .shortened), systemImage: "bell")
                                .font(.caption).foregroundStyle(Color(red: 0.76, green: 0.48, blue: 0.36))
                        }
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(ink.opacity(0.25))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) { Rectangle().fill(ink.opacity(0.08)).frame(height: 1) }
    }

    private var isComplete: Bool {
        note.isCompleted(on: completionDate)
    }
}
