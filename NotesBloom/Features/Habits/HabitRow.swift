import SwiftUI
import SwiftData

struct HabitRow: View {
    @Environment(\.modelContext) private var context
    let habit: any Habit
    let ink: Color
    let dates: [Date]
    let logs: [HabitLog]
    let showsDivider: Bool
    @State private var selectedDate: Date?
    @State private var minutesAmount = ""
    @State private var showingMinutesPrompt = false

    var body: some View {
        HStack(spacing: 6) {
            NavigationLink {
                HabitEditorView(habit: habit)
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: habit.iconName ?? "sparkles")
                        .font(.system(size: 19, weight: .regular))
                        .symbolRenderingMode(.monochrome)
                        .foregroundStyle(ink.opacity(0.82))
                        .frame(width: 30, height: 30, alignment: .center)
                        .background(AppTheme.iconTile, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    Text(habit.title.isEmpty ? "Untitled habit" : habit.title)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(ink.opacity(0.92))
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(minHeight: 30, alignment: .center)
            }
            .buttonStyle(.plain)

            ForEach(dates, id: \.self) { date in
                let amount = habit.loggedAmount(on: date, logs: logs)
                let complete = habit.isDayComplete(on: date, logs: logs)
                Button {
                    if habit.isMinutesBased {
                        selectedDate = date
                        minutesAmount = amount == 0 ? "" : String(amount)
                        showingMinutesPrompt = true
                    } else {
                        toggleCount(on: date, amount: amount)
                    }
                } label: {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(complete ? AppTheme.accent : AppTheme.cream.opacity(0.9))
                        .frame(width: 28, height: 28)
                        .overlay {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(complete ? AppTheme.accent : ink.opacity(0.13), lineWidth: 0.75)
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(habit.title), \(date.formatted(date: .complete, time: .omitted)), \(complete ? "goal reached" : "not complete")")
            }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) {
            if showsDivider {
                Rectangle().fill(ink.opacity(0.22)).frame(height: 0.75)
            }
        }
        .alert("Log minutes", isPresented: $showingMinutesPrompt) {
            TextField("Minutes", text: $minutesAmount)
                .keyboardType(.numberPad)
            Button("Cancel", role: .cancel) { }
            Button("Save", action: saveMinutes)
        } message: {
            Text("Enter the total minutes for this day.")
        }
    }

    private func toggleCount(on date: Date, amount: Int) {
        if amount > 0 {
            deleteLogs(on: date)
        } else {
            context.insert(HabitLog(habitID: habit.id, date: date, amount: 1))
        }
    }

    private func saveMinutes() {
        guard let date = selectedDate else { return }
        let value = max(0, Int(minutesAmount) ?? 0)
        deleteLogs(on: date)
        if value > 0 {
            context.insert(HabitLog(habitID: habit.id, date: date, amount: value))
        }
    }

    private func deleteLogs(on date: Date) {
        for log in logs where log.habitID == habit.id && Calendar.current.isDate(log.date, inSameDayAs: date) {
            context.delete(log)
        }
    }
}
