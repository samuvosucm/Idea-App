import Foundation
import SwiftData

@Model
final class Note {
    var id: UUID
    var title: String
    var body: String
    var createdAt: Date
    var taskDate: Date?
    var reminderAt: Date?
    var isCompleted: Bool
    var repeatsDaily: Bool?
    var lastCompletedAt: Date?
    var completedDayKeys: String?

    init(id: UUID = UUID(), title: String = "", body: String = "", createdAt: Date = .now, taskDate: Date? = nil, reminderAt: Date? = nil, isCompleted: Bool = false, repeatsDaily: Bool? = false, lastCompletedAt: Date? = nil, completedDayKeys: String? = nil) {
        self.id = id
        self.title = title
        self.body = body
        self.createdAt = createdAt
        self.taskDate = taskDate
        self.reminderAt = reminderAt
        self.isCompleted = isCompleted
        self.repeatsDaily = repeatsDaily
        self.lastCompletedAt = lastCompletedAt
        self.completedDayKeys = completedDayKeys
    }

    func isCompleted(on date: Date, calendar: Calendar = .current) -> Bool {
        guard repeatsDaily == true else { return isCompleted }
        let keys = Set((completedDayKeys ?? "").split(separator: ",").map(String.init))
        if keys.contains(Self.dayKey(for: date, calendar: calendar)) { return true }
        return keys.isEmpty && lastCompletedAt.map { calendar.isDate($0, inSameDayAs: date) } == true
    }

    func setCompleted(_ completed: Bool, on date: Date, calendar: Calendar = .current) {
        guard repeatsDaily == true else {
            isCompleted = completed
            return
        }

        let key = Self.dayKey(for: date, calendar: calendar)
        var keys = Set((completedDayKeys ?? "").split(separator: ",").map(String.init))
        if keys.isEmpty, let legacyDate = lastCompletedAt {
            keys.insert(Self.dayKey(for: legacyDate, calendar: calendar))
        }
        if completed {
            keys.insert(key)
        } else {
            keys.remove(key)
        }
        completedDayKeys = keys.sorted().joined(separator: ",")
        lastCompletedAt = nil
    }

    private static func dayKey(for date: Date, calendar: Calendar) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
    }
}
