import Foundation
import SwiftData

enum PersonTag: String, CaseIterable, Identifiable {
    case friend = "Friend"
    case family = "Family"

    var id: String { rawValue }
}

@Model
final class Person {
    var id: UUID
    var name: String
    var birthday: Date
    var tag: String?

    init(id: UUID = UUID(), name: String = "", birthday: Date = .now, tag: String? = PersonTag.friend.rawValue) {
        self.id = id
        self.name = name
        self.birthday = birthday
        self.tag = tag
    }
}
