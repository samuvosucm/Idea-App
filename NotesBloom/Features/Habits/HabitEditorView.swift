import SwiftUI
import SwiftData
import UserNotifications

private struct HabitIconChoice: Identifiable {
    let name: String
    let symbol: String
    var id: String { symbol }
}

struct HabitEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query private var yesNoHabits: [YesNoHabit]
    @Query private var minutesHabits: [MinutesHabit]
    @State private var title: String
    @State private var selectedLabel: String
    @State private var selectedIcon: String
    @State private var selectedGoalKind: HabitGoalKind
    @State private var selectedPeriod: HabitPeriod
    @State private var targetAmount: String
    @State private var newLabel = ""
    @State private var hasReminder: Bool
    @State private var reminderAt: Date
    private let habit: (any Habit)?
    private let createLabelChoice = "__create_new_label__"
    private let iconChoices = [
        HabitIconChoice(name: "Reading", symbol: "book"),
        HabitIconChoice(name: "Books", symbol: "books.vertical"),
        HabitIconChoice(name: "Writing", symbol: "pencil"),
        HabitIconChoice(name: "Learning", symbol: "brain.head.profile"),
        HabitIconChoice(name: "Piano", symbol: "pianokeys"),
        HabitIconChoice(name: "Music", symbol: "music.note"),
        HabitIconChoice(name: "Guitar", symbol: "guitar"),
        HabitIconChoice(name: "Headphones", symbol: "headphones"),
        HabitIconChoice(name: "Running", symbol: "figure.run"),
        HabitIconChoice(name: "Walking", symbol: "figure.walk"),
        HabitIconChoice(name: "Yoga", symbol: "figure.yoga"),
        HabitIconChoice(name: "Weights", symbol: "dumbbell"),
        HabitIconChoice(name: "Cycling", symbol: "bicycle"),
        HabitIconChoice(name: "Basketball", symbol: "basketball"),
        HabitIconChoice(name: "Water", symbol: "drop"),
        HabitIconChoice(name: "Bottle", symbol: "waterbottle"),
        HabitIconChoice(name: "Coffee", symbol: "cup.and.saucer"),
        HabitIconChoice(name: "Food", symbol: "fork.knife"),
        HabitIconChoice(name: "Sleep", symbol: "bed.double"),
        HabitIconChoice(name: "Moon", symbol: "moon.zzz"),
        HabitIconChoice(name: "Morning", symbol: "sun.max"),
        HabitIconChoice(name: "Alarm", symbol: "alarm"),
        HabitIconChoice(name: "Nature", symbol: "leaf"),
        HabitIconChoice(name: "Flowers", symbol: "flower"),
        HabitIconChoice(name: "Garden", symbol: "tree"),
        HabitIconChoice(name: "Mindfulness", symbol: "hands.sparkles"),
        HabitIconChoice(name: "Health", symbol: "heart"),
        HabitIconChoice(name: "Medicine", symbol: "pills"),
        HabitIconChoice(name: "Teeth", symbol: "toothbrush"),
        HabitIconChoice(name: "Art", symbol: "paintpalette"),
        HabitIconChoice(name: "Photography", symbol: "camera"),
        HabitIconChoice(name: "Computer", symbol: "laptopcomputer"),
        HabitIconChoice(name: "Home", symbol: "house"),
        HabitIconChoice(name: "Dog", symbol: "dog"),
        HabitIconChoice(name: "Cat", symbol: "cat"),
        HabitIconChoice(name: "Pets", symbol: "pawprint"),
        HabitIconChoice(name: "Outside", symbol: "globe.americas"),
        HabitIconChoice(name: "Journal", symbol: "book.closed"),
        HabitIconChoice(name: "News", symbol: "newspaper"),
        HabitIconChoice(name: "Planning", symbol: "calendar"),
        HabitIconChoice(name: "Cleaning", symbol: "sparkles"),
        HabitIconChoice(name: "Stretching", symbol: "figure.cooldown")
    ]

    private var availableLabels: [String] {
        let labels = yesNoHabits.compactMap(\.label) + minutesHabits.compactMap(\.label)
        return Array(Set(labels.compactMap { value in
            let label = value.trimmingCharacters(in: .whitespacesAndNewlines)
            return label.isEmpty ? nil : label
        })).sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    init(habit: (any Habit)? = nil) {
        self.habit = habit
        let initialGoalKind = habit?.goalKind ?? .yesNo
        _title = State(initialValue: habit?.title ?? "")
        _selectedLabel = State(initialValue: habit?.label ?? "")
        _selectedIcon = State(initialValue: habit?.iconName ?? "sparkles")
        _selectedGoalKind = State(initialValue: initialGoalKind)
        _selectedPeriod = State(initialValue: (habit as? MinutesHabit)?.period ?? .daily)
        _targetAmount = State(initialValue: String(habit?.goalTarget ?? initialGoalKind.defaultTarget))
        _hasReminder = State(initialValue: habit?.reminderAt != nil)
        _reminderAt = State(initialValue: habit?.reminderAt ?? Calendar.current.date(byAdding: .day, value: 7, to: .now)!)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Habit name", text: $title).font(.system(.title3, design: .rounded))
                }
                Section("Label") {
                    Picker("Label", selection: $selectedLabel) {
                        Text("No label").tag("")
                        ForEach(availableLabels, id: \.self) { label in
                            Text(label).tag(label)
                        }
                        Text("Create new label…").tag(createLabelChoice)
                    }
                    if selectedLabel == createLabelChoice {
                        TextField("New label", text: $newLabel)
                            .textInputAutocapitalization(.words)
                    }
                }
                Section("Icon") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 10) {
                        ForEach(iconChoices) { choice in
                            Button {
                                selectedIcon = choice.symbol
                            } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: choice.symbol)
                                        .font(.system(size: 19, weight: .regular))
                                        .symbolRenderingMode(.monochrome)
                                    Text(choice.name)
                                        .font(.system(size: 10, weight: .medium))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.8)
                                }
                                .foregroundStyle(selectedIcon == choice.symbol ? AppTheme.accent : AppTheme.ink.opacity(0.75))
                                .frame(maxWidth: .infinity, minHeight: 54)
                                .background(selectedIcon == choice.symbol ? AppTheme.accent.opacity(0.12) : AppTheme.card.opacity(0.45), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(selectedIcon == choice.symbol ? AppTheme.accent.opacity(0.7) : .clear, lineWidth: 1)
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(choice.name)
                            .accessibilityAddTraits(selectedIcon == choice.symbol ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 4)
                }
                Section("Goal") {
                    Picker("Type", selection: $selectedGoalKind) {
                        ForEach(HabitGoalKind.allCases) { kind in
                            Text(kind.title).tag(kind)
                        }
                    }
                    if selectedGoalKind == .minutes {
                        Picker("Repeat", selection: $selectedPeriod) {
                            Text("Every day").tag(HabitPeriod.daily)
                            Text("Per week").tag(HabitPeriod.weekly)
                        }
                    }
                    TextField(goalAmountPrompt, text: $targetAmount)
                        .keyboardType(.numberPad)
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
            .navigationTitle(habit == nil ? "New habit" : "Edit habit")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: selectedGoalKind) { _, newKind in
                targetAmount = String(newKind.defaultTarget)
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Save") { save() }.fontWeight(.semibold) }
            }
        }
    }

    private func save() {
        if let habit {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [habit.id.uuidString])
        }
        let enteredTarget = max(1, Int(targetAmount) ?? selectedGoalKind.defaultTarget)
        let target = selectedGoalKind == .yesNo ? min(enteredTarget, 7) : enteredTarget

        let savedHabit: any Habit
        if selectedGoalKind == .minutes, let minutesHabit = habit as? MinutesHabit {
            savedHabit = minutesHabit
            minutesHabit.targetMinutes = target
            minutesHabit.period = selectedPeriod
        } else if selectedGoalKind == .yesNo, let yesNoHabit = habit as? YesNoHabit {
            savedHabit = yesNoHabit
            yesNoHabit.weeklyTarget = target
        } else {
            if let habit {
                delete(habit)
            }
            let id = habit?.id ?? UUID()
            let createdAt = habit?.createdAt ?? .now
            if selectedGoalKind == .minutes {
                let newHabit = MinutesHabit(id: id, createdAt: createdAt, targetMinutes: target, period: selectedPeriod)
                savedHabit = newHabit
                context.insert(newHabit)
            } else {
                let newHabit = YesNoHabit(id: id, createdAt: createdAt, weeklyTarget: target)
                savedHabit = newHabit
                context.insert(newHabit)
            }
        }
        savedHabit.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        savedHabit.iconName = selectedIcon
        let label = selectedLabel == createLabelChoice ? newLabel : selectedLabel
        let trimmedLabel = label.trimmingCharacters(in: .whitespacesAndNewlines)
        savedHabit.label = trimmedLabel.isEmpty ? nil : trimmedLabel
        savedHabit.reminderAt = hasReminder ? reminderAt : nil
        if hasReminder { scheduleReminder(for: savedHabit) }
        dismiss()
    }

    private func delete(_ habit: any Habit) {
        if let habit = habit as? YesNoHabit { context.delete(habit) }
        if let habit = habit as? MinutesHabit { context.delete(habit) }
    }

    private var goalAmountPrompt: String {
        switch selectedGoalKind {
        case .yesNo: "Times per week"
        case .minutes: "Minutes"
        }
    }

    private func scheduleReminder(for habit: any Habit) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = habit.title.isEmpty ? "A habit reminder" : habit.title
            content.body = "Time for your habit."
            content.sound = .default
            let components = Calendar.current.dateComponents([.hour, .minute], from: reminderAt)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(identifier: habit.id.uuidString, content: content, trigger: trigger)
            center.add(request)
        }
    }
}

#Preview("Habit editor") {
    HabitEditorView()
        .modelContainer(for: [YesNoHabit.self, MinutesHabit.self, HabitLog.self], inMemory: true)
}
