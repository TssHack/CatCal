import Foundation

struct JalaliDateComponents: Hashable {
    let year: Int
    let month: Int
    let day: Int
}

struct CalendarDayCell: Identifiable, Hashable {
    let id: String
    let date: Date?
    let jalaliDay: Int?
    let gregorianDay: Int?
    let isToday: Bool
    let isFriday: Bool
}

enum JalaliCalendarEngine {
    static let persianCalendar: Calendar = {
        var cal = Calendar(identifier: .persian)
        cal.timeZone = TimeZone(identifier: "Asia/Tehran") ?? .current
        cal.firstWeekday = 7 // Saturday (شنبه)
        return cal
    }()

    static let gregorianCalendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Asia/Tehran") ?? .current
        return cal
    }()

    static let hijriCalendar: Calendar = {
        var cal = Calendar(identifier: .islamicUmmAlQura)
        cal.timeZone = TimeZone(identifier: "Asia/Tehran") ?? .current
        return cal
    }()

    private static let isoFormatter: DateFormatter = {
        let df = DateFormatter()
        df.calendar = Calendar(identifier: .gregorian)
        df.locale = Locale(identifier: "en_US_POSIX")
        df.timeZone = TimeZone(identifier: "Asia/Tehran") ?? .current
        df.dateFormat = "yyyy-MM-dd"
        return df
    }()

    static func isoKey(for date: Date) -> String {
        isoFormatter.string(from: date)
    }

    static func jalaliComponents(from date: Date) -> JalaliDateComponents {
        let c = persianCalendar.dateComponents([.year, .month, .day], from: date)
        return JalaliDateComponents(
            year: c.year ?? 1404,
            month: c.month ?? 1,
            day: c.day ?? 1
        )
    }

    static func date(fromJalaliYear year: Int, month: Int, day: Int) -> Date? {
        var c = DateComponents()
        c.year = year
        c.month = month
        c.day = day
        c.hour = 12
        return persianCalendar.date(from: c)
    }

    static func isFriday(_ date: Date) -> Bool {
        // In Foundation Calendar, Friday is weekday 6
        persianCalendar.component(.weekday, from: date) == 6
    }

    static func isSameDay(_ a: Date, _ b: Date) -> Bool {
        persianCalendar.isDate(a, inSameDayAs: b)
    }

    /// Generates a 7-column Saturday-first grid for the given Jalali year & month
    static func monthCells(year: Int, month: Int) -> [CalendarDayCell] {
        guard let firstOfMonth = date(fromJalaliYear: year, month: month, day: 1),
              let dayRange = persianCalendar.range(of: .day, in: .month, for: firstOfMonth) else {
            return []
        }

        // Convert Foundation weekday (Sun=1..Sat=7) into Saturday-first index (Sat=0..Fri=6)
        let firstWeekday = persianCalendar.component(.weekday, from: firstOfMonth)
        let leadingEmptyCount = (firstWeekday % 7)

        var cells: [CalendarDayCell] = []
        for i in 0..<leadingEmptyCount {
            cells.append(CalendarDayCell(id: "empty-\(year)-\(month)-\(i)", date: nil, jalaliDay: nil, gregorianDay: nil, isToday: false, isFriday: false))
        }

        let today = Date()
        for day in dayRange {
            if let d = date(fromJalaliYear: year, month: month, day: day) {
                let gDay = gregorianCalendar.component(.day, from: d)
                cells.append(
                    CalendarDayCell(
                        id: "\(year)-\(month)-\(day)",
                        date: d,
                        jalaliDay: day,
                        gregorianDay: gDay,
                        isToday: isSameDay(d, today),
                        isFriday: isFriday(d)
                    )
                )
            }
        }
        return cells
    }

    static func shiftMonth(year: Int, month: Int, delta: Int) -> (year: Int, month: Int) {
        var newMonth = month + delta
        var newYear = year
        while newMonth > 12 {
            newMonth -= 12
            newYear += 1
        }
        while newMonth < 1 {
            newMonth += 12
            newYear -= 1
        }
        return (newYear, newMonth)
    }

    static func formattedJalaliFull(_ date: Date, lang: AppLanguage) -> String {
        let j = jalaliComponents(from: date)
        let monthName = AppStrings.jalaliMonthName(j.month, lang: lang)
        let dayStr = AppStrings.formatNumber(j.day, lang: lang)
        let yearStr = AppStrings.formatNumber(j.year, lang: lang)
        return "\(dayStr) \(monthName) \(yearStr)"
    }

    static func formattedGregorian(_ date: Date, lang: AppLanguage) -> String {
        let df = DateFormatter()
        df.calendar = gregorianCalendar
        df.locale = lang.locale
        df.dateFormat = "d MMM yyyy"
        return df.string(from: date)
    }

    static func formattedHijri(_ date: Date, lang: AppLanguage) -> String {
        let df = DateFormatter()
        df.calendar = hijriCalendar
        df.locale = lang.locale
        df.dateFormat = "d MMM yyyy"
        return df.string(from: date)
    }

    /// Calculates days remaining until the next yearly occurrence of a birthday (Jalali month/day)
    static func daysUntilNextBirthday(birthDate: Date, from now: Date = Date()) -> Int {
        let b = jalaliComponents(from: birthDate)
        let today = jalaliComponents(from: now)
        let startToday = persianCalendar.startOfDay(for: now)

        if let thisYearDate = date(fromJalaliYear: today.year, month: b.month, day: b.day) {
            let startTarget = persianCalendar.startOfDay(for: thisYearDate)
            let diff = persianCalendar.dateComponents([.day], from: startToday, to: startTarget).day ?? 0
            if diff >= 0 {
                return diff
            }
        }

        if let nextYearDate = date(fromJalaliYear: today.year + 1, month: b.month, day: b.day) {
            let startTarget = persianCalendar.startOfDay(for: nextYearDate)
            return max(0, persianCalendar.dateComponents([.day], from: startToday, to: startTarget).day ?? 0)
        }
        return 0
    }
}
