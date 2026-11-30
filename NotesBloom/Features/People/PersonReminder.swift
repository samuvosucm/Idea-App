import Foundation
import SwiftData

@Model
final class PersonReminder {
    var id: UUID
    var personName: String
    var title: String
    var details: String
    var eventDate: Date?
    var repeatsYearly: Bool
    var sendsNotification: Bool

    init(
        id: UUID = UUID(),
        personName: String = "",
        title: String = "",
        details: String = "",
        eventDate: Date? = nil,
        repeatsYearly: Bool = false,
        sendsNotification: Bool = false
    ) {
        self.id = id
        self.personName = personName
        self.title = title
        self.details = details
        self.eventDate = eventDate
        self.repeatsYearly = repeatsYearly
        self.sendsNotification = sendsNotification
    }
}
