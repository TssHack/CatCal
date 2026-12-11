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

    func schedule(for event: PersonalEvent, lang: AppLanguage, userName: String = "") {
        let content = UNMutableNotificationContent()
        let cleanName = userName.trimmingCharacters(in: .whitespacesAndNewlines)

        switch event.kind {
        case .birthday:
            content.title = lang == .fa ? "🎂 تولد مبارک!" : "🎂 Happy Birthday!"
            if lang == .fa {
                content.body = cleanName.isEmpty
                    ? "امروز \(event.title) هست — یادت نره تبریک بگی! :3"
                    : "\(cleanName) جان، امروز \(event.title) هست — یادت نره تبریک بگی! :3"
            } else {
                content.body = cleanName.isEmpty
                    ? "Today is \(event.title) — don't forget to send a wish! :3"
                    : "Hey \(cleanName), today is \(event.title) — don't forget to send a wish! :3"
            }
        case .event:
            content.title = "📌 \(event.title)"
            if !event.notes.isEmpty {
                content.body = event.notes
            } else if lang == .fa {
                content.body = cleanName.isEmpty
                    ? "یادآور CatCal برای امروز 🐾"
                    : "\(cleanName) جان، یادآور CatCal برای امروزت 🐾"
            } else {
                content.body = cleanName.isEmpty
                    ? "CatCal reminder for today 🐾"
                    : "Hey \(cleanName), here's your CatCal reminder 🐾"
            }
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

    func sendTestNotification(lang: AppLanguage, userName: String) {
        let cleanName = userName.trimmingCharacters(in: .whitespacesAndNewlines)
        let content = UNMutableNotificationContent()
        content.title = lang == .fa ? "🐾 یادآور آزمایشی CatCal" : "🐾 CatCal Test Reminder"
        if lang == .fa {
            content.body = cleanName.isEmpty
                ? "نوتیفیکیشن‌ها با موفقیت فعال هستند! :3"
                : "سلام \(cleanName) جان! نوتیفیکیشن‌های شخصی‌سازی‌شده‌ات آماده کارن :3"
        } else {
            content.body = cleanName.isEmpty
                ? "Notifications are active and ready! :3"
                : "Hey \(cleanName)! Your personalized CatCal reminders are ready :3"
        }
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false)
        let req = UNNotificationRequest(identifier: "catcal-test-\(UUID().uuidString)", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }

    func cancel(eventId: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [eventId.uuidString])
    }
}
