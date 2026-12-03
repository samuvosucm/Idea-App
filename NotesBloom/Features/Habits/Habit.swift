import Foundation
import SwiftData

enum HabitGoalKind: String, CaseIterable, Identifiable, Hashable {
    case yesNo
    case minutes

    var id: String { rawValue }

    var title: String {
        switch self {
        case .yesNo: "Yes / no"
        case .minutes: "Minutes"
        }
    }

    var defaultTarget: Int { self == .yesNo ? 3 : 20 }
}

enum HabitPeriod: String, CaseIterable, Identifiable, Hashable {
    case daily
    case weekly

    var id: String { rawValue }
}

protocol Habit: AnyObject, Identifiable where ID == UUID {
    var id: UUID { get }
    var title: String { get set }
    var createdAt: Date { get }
    var reminderAt: Date? { get set }
    var label: String? { get set }
    var iconName: String? { get set }
    var goalKind: HabitGoalKind { get }
    var goalTarget: Int { get }
    var period: HabitPeriod { get }
}

struct HabitReference: Identifiable {
    let habit: any Habit
    var id: UUID { habit.id }
}

@Model
final class YesNoHabit: Habit {
    var id: UUID
    var title: String
    var createdAt: Date
    var reminderAt: Date?
    var label: String?
    var iconName: String?
    var weeklyTarget: Int

    var goalKind: HabitGoalKind { .yesNo }
    var goalTarget: Int { weeklyTarget }
    var period: HabitPeriod { .weekly }

    init(
        id: UUID = UUID(),
        title: String = "",
        createdAt: Date = .now,
        reminderAt: Date? = nil,
        label: String? = nil,
        iconName: String? = nil,
        weeklyTarget: Int = 3
    ) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.reminderAt = reminderAt
        self.label = label
        self.iconName = iconName
        self.weeklyTarget = weeklyTarget
    }
}

@Model
final class MinutesHabit: Habit {
    var id: UUID
    var title: String
    var createdAt: Date
    var reminderAt: Date?
    var label: String?
    var iconName: String?
    var targetMinutes: Int
    var periodRawValue: String

    var goalKind: HabitGoalKind { .minutes }
    var goalTarget: Int { targetMinutes }
    var period: HabitPeriod {
        get { HabitPeriod(rawValue: periodRawValue) ?? .daily }
        set { periodRawValue = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        title: String = "",
        createdAt: Date = .now,
        reminderAt: Date? = nil,
        label: String? = nil,
        iconName: String? = nil,
        targetMinutes: Int = 20,
        period: HabitPeriod = .daily
    ) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.reminderAt = reminderAt
        self.label = label
        self.iconName = iconName
        self.targetMinutes = targetMinutes
        self.periodRawValue = period.rawValue
    }
}

extension Habit {
    func loggedAmount(on date: Date, logs: [HabitLog], calendar: Calendar = .current) -> Int {
        logs.filter { $0.habitID == id && calendar.isDate($0.date, inSameDayAs: date) }
            .reduce(0) { $0 + $1.amount }
    }

    func isDayComplete(on date: Date, logs: [HabitLog], calendar: Calendar = .current) -> Bool {
        let amount = loggedAmount(on: date, logs: logs, calendar: calendar)
        if goalKind == .minutes && period == .daily { return amount >= goalTarget }
        return amount > 0
    }

    func progress(inWeekOf date: Date, logs: [HabitLog], calendar: Calendar = .current) -> Int {
        if goalKind == .minutes && period == .daily {
            return loggedAmount(on: date, logs: logs, calendar: calendar)
        }
        guard let interval = calendar.dateInterval(of: .weekOfYear, for: date) else { return 0 }
        return logs.filter { $0.habitID == id && interval.contains($0.date) }
            .reduce(0) { $0 + $1.amount }
    }

    func goalIsMet(inWeekOf date: Date, logs: [HabitLog], calendar: Calendar = .current) -> Bool {
        progress(inWeekOf: date, logs: logs, calendar: calendar) >= goalTarget
    }
}

@Model
final class HabitLog {
    var id: UUID
    var habitID: UUID
    var date: Date
    var amount: Int

    init(id: UUID = UUID(), habitID: UUID, date: Date, amount: Int) {
        self.id = id
        self.habitID = habitID
        self.date = Calendar.current.startOfDay(for: date)
        self.amount = amount
    }
}
