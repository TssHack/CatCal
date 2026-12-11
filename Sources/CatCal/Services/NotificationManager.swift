import Foundation
import UserNotifications

final class NotificationManager: NSObject, UNUserNotificationCenterDelegate, ObservableObject {
    static let shared = NotificationManager()

    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined
    @Published var pendingCount: Int = 0

    private override init() {
        super.init()
    }

    /// Call once at app startup so foreground banners & sounds are ALWAYS delivered!
    func configure() {
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        refreshStatus()
    }

    func refreshStatus() {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.authorizationStatus = settings.authorizationStatus
            }
        }
        center.getPendingNotificationRequests { reqs in
            DispatchQueue.main.async {
                self.pendingCount = reqs.count
            }
        }
    }

    // Crucial iOS Delegate: allows banners + sound + badge while app is open in foreground!
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list, .sound, .badge])
    }

    func requestAuthorization(completion: ((Bool) -> Void)? = nil) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async {
                self.refreshStatus()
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
        UNUserNotificationCenter.current().add(request) { _ in
            self.refreshStatus()
        }
    }

    func scheduleTaskReminder(id: UUID, title: String, scheduledDate: Date, lang: AppLanguage, userName: String) {
        let cleanName = userName.trimmingCharacters(in: .whitespacesAndNewlines)
        let content = UNMutableNotificationContent()
        content.title = lang == .fa ? "⏰ وقت انجام کار رسید!" : "⏰ Task Reminder!"
        if lang == .fa {
            content.body = cleanName.isEmpty ? title : "\(cleanName) جان، نوبت «\(title)» رسیده 🐾"
        } else {
            content.body = cleanName.isEmpty ? title : "Hey \(cleanName), time for: \(title) 🐾"
        }
        content.sound = .default

        let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: scheduledDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let req = UNNotificationRequest(identifier: "task-\(id.uuidString)", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req) { _ in
            self.refreshStatus()
        }
    }

    func sendTestNotification(lang: AppLanguage, userName: String) {
        let cleanName = userName.trimmingCharacters(in: .whitespacesAndNewlines)
        let content = UNMutableNotificationContent()
        content.title = lang == .fa ? "🐾 یادآور آزمایشی CatCal" : "🐾 CatCal Test Reminder"
        if lang == .fa {
            content.body = cleanName.isEmpty
                ? "نوتیفیکیشن‌ها با موفقیت فعال هستند! :3"
                : "سلام \(cleanName) جان! نوتیفیکیشن‌های شخصی‌سازی‌شده‌ات با موفقیت کار می‌کنن :3"
        } else {
            content.body = cleanName.isEmpty
                ? "Notifications are active and working! :3"
                : "Hey \(cleanName)! Your personalized CatCal notifications are working :3"
        }
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 2, repeats: false)
        let req = UNNotificationRequest(identifier: "catcal-test-\(UUID().uuidString)", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req) { _ in
            self.refreshStatus()
        }
    }

    func cancel(eventId: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [eventId.uuidString, "task-\(eventId.uuidString)"]
        )
        refreshStatus()
    }
}
