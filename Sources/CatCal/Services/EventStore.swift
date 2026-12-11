import Foundation

@MainActor
final class EventStore: ObservableObject {
    @Published var events: [PersonalEvent] = []

    private let storageKey = "catcal_personal_events_v1"

    init() {
        load()
    }

    func add(_ event: PersonalEvent, lang: AppLanguage, userName: String = "") {
        events.append(event)
        save()
        if event.notifyEnabled {
            NotificationManager.shared.schedule(for: event, lang: lang, userName: userName)
        }
    }

    func delete(_ event: PersonalEvent) {
        events.removeAll { $0.id == event.id }
        save()
        NotificationManager.shared.cancel(eventId: event.id)
    }

    func events(on date: Date) -> [PersonalEvent] {
        let targetJ = JalaliCalendarEngine.jalaliComponents(from: date)
        return events.filter { ev in
            switch ev.kind {
            case .birthday:
                // Birthdays recur every year on the same Jalali month & day
                let bJ = JalaliCalendarEngine.jalaliComponents(from: ev.date)
                return bJ.month == targetJ.month && bJ.day == targetJ.day
            case .event:
                return JalaliCalendarEngine.isSameDay(ev.date, date)
            }
        }
    }

    var upcomingBirthdays: [PersonalEvent] {
        events
            .filter { $0.kind == .birthday }
            .sorted {
                JalaliCalendarEngine.daysUntilNextBirthday(birthDate: $0.date)
                    < JalaliCalendarEngine.daysUntilNextBirthday(birthDate: $1.date)
            }
    }

    var personalEventsSorted: [PersonalEvent] {
        events
            .filter { $0.kind == .event }
            .sorted { $0.date < $1.date }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(events) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([PersonalEvent].self, from: data) else {
            return
        }
        events = decoded
    }
}
