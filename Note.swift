import Foundation
import SwiftData

@Model
final class Note {
    var id: UUID
    var title: String
    var body: String
    var createdAt: Date
    var reminderAt: Date?

    init(id: UUID = UUID(), title: String = "", body: String = "", createdAt: Date = .now, reminderAt: Date? = nil) {
        self.id = id
        self.title = title
        self.body = body
        self.createdAt = createdAt
        self.reminderAt = reminderAt
    }
}
