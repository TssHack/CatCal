import Foundation

enum PersonalEventKind: String, CaseIterable, Codable, Identifiable {
    case birthday
    case event

    var id: String { rawValue }
}

struct PersonalEvent: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var kind: PersonalEventKind
    var date: Date
    var catColor: CatBlobColor = .babyPink
    var notifyEnabled: Bool = true
    var reminderHour: Int = 9
    var reminderMinute: Int = 0
    var notes: String = ""
}
