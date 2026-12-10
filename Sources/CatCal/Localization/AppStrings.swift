import SwiftUI

enum AppLanguage: String, CaseIterable, Codable, Identifiable {
    case fa
    case en

    var id: String { rawValue }

    var layoutDirection: LayoutDirection {
        self == .fa ? .rightToLeft : .leftToRight
    }

    var displayName: String {
        switch self {
        case .fa: return "فارسی"
        case .en: return "English"
        }
    }

    var locale: Locale {
        Locale(identifier: self == .fa ? "fa_IR" : "en_US")
    }
}

enum AppStrings {
    static func formatDigits(_ text: String, lang: AppLanguage) -> String {
        guard lang == .fa else { return text }
        let persianDigits = ["۰", "۱", "۲", "۳", "۴", "۵", "۶", "۷", "۸", "۹"]
        var result = ""
        for ch in text {
            if let ascii = ch.asciiValue, ascii >= 48 && ascii <= 57 {
                result.append(persianDigits[Int(ascii - 48)])
            } else {
                result.append(ch)
            }
        }
        return result
    }

    static func formatNumber(_ value: Int, lang: AppLanguage) -> String {
        formatDigits(String(value), lang: lang)
    }

    static func jalaliMonthName(_ month: Int, lang: AppLanguage) -> String {
        let fa = [
            "فروردین", "اردیبهشت", "خرداد", "تیر", "مرداد", "شهریور",
            "مهر", "آبان", "آذر", "دی", "بهمن", "اسفند"
        ]
        let en = [
            "Farvardin", "Ordibehesht", "Khordad", "Tir", "Mordad", "Shahrivar",
            "Mehr", "Aban", "Azar", "Dey", "Bahman", "Esfand"
        ]
        let idx = max(0, min(11, month - 1))
        return lang == .fa ? fa[idx] : en[idx]
    }

    /// Weekdays ordered Saturday -> Friday (Iranian calendar week)
    static func shortWeekdays(lang: AppLanguage) -> [String] {
        lang == .fa
            ? ["ش", "ی", "د", "س", "چ", "پ", "ج"]
            : ["Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri"]
    }

    // Tabs
    static func tabCalendar(_ l: AppLanguage) -> String { l == .fa ? "تقویم" : "Calendar" }
    static func tabEvents(_ l: AppLanguage) -> String { l == .fa ? "رویدادها" : "Events" }
    static func tabHub(_ l: AppLanguage) -> String { l == .fa ? "ابزارها" : "Hub" }
    static func tabSettings(_ l: AppLanguage) -> String { l == .fa ? "تنظیمات" : "Settings" }

    // Calendar Screen
    static func today(_ l: AppLanguage) -> String { l == .fa ? "امروز" : "Today" }
    static func officialHoliday(_ l: AppLanguage) -> String { l == .fa ? "تعطیل رسمی" : "Public Holiday" }
    static func fridayWeekend(_ l: AppLanguage) -> String { l == .fa ? "جمعه • تعطیل هفتگی" : "Friday • Weekend" }
    static func culturalOccasion(_ l: AppLanguage) -> String { l == .fa ? "مناسبت فرهنگی" : "Cultural" }
    static func noEventsToday(_ l: AppLanguage) -> String {
        l == .fa ? "مناسبت یا رویدادی ثبت نشده — فقط آرامش :3" : "nothing scheduled — just vibes :3"
    }
    static func addEventForDay(_ l: AppLanguage) -> String { l == .fa ? "افزودن رویداد / تولد" : "Add Event / Birthday" }
    static func gregorianLabel(_ l: AppLanguage) -> String { l == .fa ? "میلادی" : "Gregorian" }
    static func hijriLabel(_ l: AppLanguage) -> String { l == .fa ? "قمری" : "Hijri" }

    // Events & Birthdays
    static func eventsTitle(_ l: AppLanguage) -> String { l == .fa ? "تولدها و رویدادها" : "Birthdays & Events" }
    static func birthdaysSection(_ l: AppLanguage) -> String { l == .fa ? "تولدهای پیش‌رو" : "Upcoming Birthdays" }
    static func personalEventsSection(_ l: AppLanguage) -> String { l == .fa ? "رویدادهای شخصی" : "Personal Events" }
    static func emptyEventsCaption(_ l: AppLanguage) -> String {
        l == .fa ? "هنوز تولد یا رویدادی ثبت نکردی!" : "no birthdays or events yet!"
    }
    static func addFirstEvent(_ l: AppLanguage) -> String { l == .fa ? "ثبت اولین رویداد" : "Add First Event" }
    static func daysLeft(_ days: Int, lang: AppLanguage) -> String {
        if days == 0 {
            return lang == .fa ? "امروز! 🎉" : "Today! 🎉"
        }
        if days == 1 {
            return lang == .fa ? "فردا" : "Tomorrow"
        }
        return lang == .fa
            ? "\(formatNumber(days, lang: .fa)) روز دیگر"
            : "in \(days) days"
    }

    // Add Event Sheet
    static func newEventTitle(_ l: AppLanguage) -> String { l == .fa ? "رویداد جدید" : "New Event" }
    static func titlePlaceholder(_ l: AppLanguage) -> String {
        l == .fa ? "مثلاً: تولد سارا یا جلسه مهم" : "e.g., Sara's Birthday or Dentist"
    }
    static func birthdayKind(_ l: AppLanguage) -> String { l == .fa ? "تولد 🎂" : "Birthday 🎂" }
    static func eventKind(_ l: AppLanguage) -> String { l == .fa ? "رویداد 📌" : "Event 📌" }
    static func reminderToggle(_ l: AppLanguage) -> String { l == .fa ? "یادآور نوتیفیکیشن" : "Notification Reminder" }
    static func save(_ l: AppLanguage) -> String { l == .fa ? "ذخیره" : "Save" }
    static func cancel(_ l: AppLanguage) -> String { l == .fa ? "انصراف" : "Cancel" }

    // Hub (Phase 2 Super-App Preview)
    static func hubTitle(_ l: AppLanguage) -> String { l == .fa ? "سوپراپ CatCal" : "CatCal Super-App" }
    static func hubSubtitle(_ l: AppLanguage) -> String {
        l == .fa ? "ماژول‌های فاز ۲ آماده اتصال به همین هسته شیشه‌ای" : "Phase 2 modules ready to plug into this Liquid Glass shell"
    }
    static func comingSoon(_ l: AppLanguage) -> String { l == .fa ? "فاز ۲ • آماده پیاده‌سازی" : "Phase 2 • Ready" }

    // Settings
    static func settingsTitle(_ l: AppLanguage) -> String { l == .fa ? "تنظیمات" : "Settings" }
    static func languageSection(_ l: AppLanguage) -> String { l == .fa ? "زبان برنامه" : "App Language" }
    static func mascotSection(_ l: AppLanguage) -> String { l == .fa ? "رنگ گربه مسکات" : "Mascot Cat Color" }
    static func notificationsSection(_ l: AppLanguage) -> String { l == .fa ? "نوتیفیکیشن‌ها" : "Notifications" }
    static func enableNotifications(_ l: AppLanguage) -> String {
        l == .fa ? "فعال‌سازی مجوز نوتیفیکیشن" : "Enable Notification Permission"
    }
    static func designedBy(_ l: AppLanguage) -> String {
        l == .fa ? "طراحی و توسعه توسط احسان فضلی" : "Designed & built by Ehsan Fazli"
    }
}
