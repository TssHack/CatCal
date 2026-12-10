import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    func requestAuthorization(completion: ((Bool) -> Void)? = nil) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async {
                completion?(granted)
            }
        }
    }

    func schedule(for event: PersonalEvent, lang: AppLanguage) {
        let content = UNMutableNotificationContent()
        switch event.kind {
        case .birthday:
            content.title = lang == .fa ? "🎂 تولد مبارک!" : "🎂 Happy Birthday!"
            content.body = lang == .fa
                ? "امروز \(event.title) هست — یادت نره تبریک بگی! :3"
                : "Today is \(event.title) — don't forget to send a wish! :3"
        case .event:
            content.title = "📌 \(event.title)"
            content.body = event.notes.isEmpty
                ? (lang == .fa ? "یادآور CatCal برای امروز" : "CatCal reminder for today")
                : event.notes
        }
        content.sound = .default

        let cal = JalaliCalendarEngine.gregorianCalendar
        var comps: DateComponents
        let repeats: Bool

        if event.kind == .birthday {
            comps = cal.dateComponents([.month, .day], from: event.date)
            repeats = true
        } else {
            comps = cal.dateComponents([.year, .month, .day], from: event.date)
            repeats = false
        }
        comps.hour = event.reminderHour
        comps.minute = event.reminderMinute

        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: repeats)
        let request = UNNotificationRequest(identifier: event.id.uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    func cancel(eventId: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [eventId.uuidString])
    }
}
