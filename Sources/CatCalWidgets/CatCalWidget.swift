import WidgetKit
import SwiftUI

// MARK: - Shared Widget Utilities & Mini Cat-Blob Canvas

private enum WidgetPersianHelper {
    static let persianCal: Calendar = {
        var c = Calendar(identifier: .persian)
        c.timeZone = TimeZone(identifier: "Asia/Tehran") ?? .current
        c.firstWeekday = 7
        return c
    }()

    static let monthNamesFa = [
        "فروردین", "اردیبهشت", "خرداد", "تیر", "مرداد", "شهریور",
        "مهر", "آبان", "آذر", "دی", "بهمن", "اسفند"
    ]

    static let weekdayShortFa = ["ش", "ی", "د", "س", "چ", "پ", "ج"]

    static func toPersianDigits(_ s: String) -> String {
        let map = ["۰", "۱", "۲", "۳", "۴", "۵", "۶", "۷", "۸", "۹"]
        return String(s.map { ch in
            if let a = ch.asciiValue, a >= 48 && a <= 57 { return Character(map[Int(a - 48)]) }
            return ch
        })
    }
}

/// Compact Pastel Cat-Blob Canvas for Home Screen Widgets
struct WidgetCatBlob: View {
    var bodyColor: Color = Color(red: 0.71, green: 0.855, blue: 1.0)
    var showPinkBow: Bool = true

    var body: some View {
        Canvas { ctx, size in
            let s = min(size.width, size.height) / 300.0
            ctx.translateBy(x: size.width / 2, y: size.height * 0.56)
            ctx.scaleBy(x: s, y: s)

            let stroke = StrokeStyle(lineWidth: 11, lineCap: .round, lineJoin: .round)

            var body = Path()
            body.move(to: CGPoint(x: -68, y: -96))
            body.addLine(to: CGPoint(x: -58, y: -144))
            body.addLine(to: CGPoint(x: -18, y: -114))
            body.addQuadCurve(to: CGPoint(x: 26, y: -113), control: CGPoint(x: 4, y: -119))
            body.addLine(to: CGPoint(x: 62, y: -146))
            body.addLine(to: CGPoint(x: 72, y: -92))
            body.addCurve(to: CGPoint(x: 98, y: 76), control1: CGPoint(x: 88, y: -58), control2: CGPoint(x: 96, y: 6))
            body.addCurve(to: CGPoint(x: 76, y: 92), control1: CGPoint(x: 98, y: 94), control2: CGPoint(x: 86, y: 102))
            body.addCurve(to: CGPoint(x: 49, y: 92), control1: CGPoint(x: 68, y: 103), control2: CGPoint(x: 56, y: 103))
            body.addCurve(to: CGPoint(x: 28, y: 84), control1: CGPoint(x: 41, y: 101), control2: CGPoint(x: 30, y: 98))
            body.addLine(to: CGPoint(x: -32, y: 84))
            body.addCurve(to: CGPoint(x: -53, y: 92), control1: CGPoint(x: -34, y: 98), control2: CGPoint(x: -45, y: 101))
            body.addCurve(to: CGPoint(x: -80, y: 92), control1: CGPoint(x: -60, y: 103), control2: CGPoint(x: -72, y: 103))
            body.addCurve(to: CGPoint(x: -100, y: 76), control1: CGPoint(x: -90, y: 102), control2: CGPoint(x: -102, y: 94))
            body.addCurve(to: CGPoint(x: -68, y: -96), control1: CGPoint(x: -96, y: 6), control2: CGPoint(x: -86, y: -56))
            body.closeSubpath()
            ctx.fill(body, with: .color(bodyColor))
            ctx.stroke(body, with: .color(.black), style: stroke)

            // Blush
            let blush = Color(red: 1.0, green: 0.56, blue: 0.69, opacity: 0.45)
            ctx.fill(Path(ellipseIn: CGRect(x: -64, y: -44, width: 38, height: 22)), with: .color(blush))
            ctx.fill(Path(ellipseIn: CGRect(x: 28, y: -44, width: 38, height: 22)), with: .color(blush))

            // Eyes & :3 mouth
            ctx.fill(Path(ellipseIn: CGRect(x: -40, y: -62, width: 13, height: 13)), with: .color(.black))
            ctx.fill(Path(ellipseIn: CGRect(x: 28, y: -62, width: 13, height: 13)), with: .color(.black))
            var mouth = Path()
            mouth.move(to: CGPoint(x: -12, y: -48))
            mouth.addQuadCurve(to: CGPoint(x: 0, y: -48), control: CGPoint(x: -6, y: -40))
            mouth.addQuadCurve(to: CGPoint(x: 12, y: -48), control: CGPoint(x: 6, y: -40))
            ctx.stroke(mouth, with: .color(.black), style: StrokeStyle(lineWidth: 8, lineCap: .round))

            if showPinkBow {
                var c = ctx
                c.translateBy(x: 54, y: -110)
                c.rotate(by: .degrees(22))
                let bow = Color(red: 1.0, green: 0.71, blue: 0.815)
                c.fill(Path(ellipseIn: CGRect(x: -32, y: -15, width: 32, height: 22)), with: .color(bow))
                c.fill(Path(ellipseIn: CGRect(x: 0, y: -15, width: 32, height: 22)), with: .color(bow))
                c.fill(Path(ellipseIn: CGRect(x: -8, y: -10, width: 16, height: 16)), with: .color(Color(red: 1.0, green: 0.64, blue: 0.77)))
            }
        }
    }
}

// ============================================================================
// MARK: - 1. Persian Calendar Widget (Lock Screen + Home Screen Small & Medium)
// ============================================================================

struct CatCalDateEntry: TimelineEntry {
    let date: Date
    let jalaliDay: String
    let jalaliMonth: String
    let jalaliYear: String
    let weekdayIndex: Int // 0 = Sat .. 6 = Fri
    let weekDays: [(label: String, dayNum: String, isToday: Bool, isFriday: Bool)]
    let gregorianShort: String
    let isFriday: Bool
}

struct CatCalDateProvider: TimelineProvider {
    func placeholder(in context: Context) -> CatCalDateEntry { makeEntry(for: Date()) }
    func getSnapshot(in context: Context, completion: @escaping (CatCalDateEntry) -> Void) { completion(makeEntry(for: Date())) }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CatCalDateEntry>) -> Void) {
        let now = Date()
        let entry = makeEntry(for: now)
        let cal = WidgetPersianHelper.persianCal
        let nextMidnight = cal.startOfDay(for: cal.date(byAdding: .day, value: 1, to: now) ?? now.addingTimeInterval(3600))
        completion(Timeline(entries: [entry], policy: .after(nextMidnight)))
    }

    private func makeEntry(for date: Date) -> CatCalDateEntry {
        let cal = WidgetPersianHelper.persianCal
        let comps = cal.dateComponents([.year, .month, .day, .weekday], from: date)
        let day = comps.day ?? 1
        let month = max(1, min(12, comps.month ?? 1))
        let year = comps.year ?? 1405
        let wd = comps.weekday ?? 7
        let satIdx = (wd % 7) // Sat=0 .. Fri=6

        // Build 7-day Persian week strip around today
        let startOfWeek = cal.date(byAdding: .day, value: -satIdx, to: date) ?? date
        var strip: [(String, String, Bool, Bool)] = []
        for i in 0..<7 {
            let d = cal.date(byAdding: .day, value: i, to: startOfWeek) ?? date
            let dNum = cal.component(.day, from: d)
            strip.append((
                WidgetPersianHelper.weekdayShortFa[i],
                WidgetPersianHelper.toPersianDigits("\(dNum)"),
                i == satIdx,
                i == 6
            ))
        }

        let df = DateFormatter()
        df.calendar = Calendar(identifier: .gregorian)
        df.locale = Locale(identifier: "en_US")
        df.dateFormat = "d MMM yyyy"

        return CatCalDateEntry(
            date: date,
            jalaliDay: WidgetPersianHelper.toPersianDigits("\(day)"),
            jalaliMonth: WidgetPersianHelper.monthNamesFa[month - 1],
            jalaliYear: WidgetPersianHelper.toPersianDigits("\(year)"),
            weekdayIndex: satIdx,
            weekDays: strip,
            gregorianShort: df.string(from: date),
            isFriday: satIdx == 6
        )
    }
}

struct CatCalDateWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: CatCalDateEntry

    var body: some View {
        switch family {
        case .accessoryInline:
            Text("🐾 \(entry.jalaliDay) \(entry.jalaliMonth) \(entry.jalaliYear)")
                .containerBackground(.clear, for: .widget)

        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 0) {
                    Text(entry.jalaliDay)
                        .font(.system(size: 20, weight: .black, design: .rounded))
                    Text(entry.jalaliMonth)
                        .font(.system(size: 8.5, weight: .bold))
                        .lineLimit(1)
                }
            }
            .containerBackground(.clear, for: .widget)

        case .accessoryRectangular:
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(entry.jalaliDay) \(entry.jalaliMonth) \(entry.jalaliYear)")
                        .font(.headline.weight(.black))
                    Text("CatCal • \(entry.gregorianShort)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .containerBackground(.clear, for: .widget)

        case .systemMedium:
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("CatCal")
                            .font(.caption2.weight(.black))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(.ultraThinMaterial, in: Capsule())
                        if entry.isFriday {
                            Text("جمعه")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.red)
                        }
                    }

                    Text("\(entry.jalaliDay) \(entry.jalaliMonth)")
                        .font(.title2.weight(.black))
                        .foregroundStyle(entry.isFriday ? Color.red : Color.black)

                    Text("\(entry.jalaliYear) • \(entry.gregorianShort)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.black.opacity(0.6))

                    Spacer(minLength: 4)

                    // 7-day Persian Week Strip
                    HStack(spacing: 4) {
                        ForEach(0..<entry.weekDays.count, id: \.self) { i in
                            let item = entry.weekDays[i]
                            VStack(spacing: 2) {
                                Text(item.label)
                                    .font(.system(size: 8.5, weight: .bold))
                                    .foregroundStyle(item.isFriday ? .red : .black.opacity(0.55))
                                Text(item.dayNum)
                                    .font(.system(size: 11, weight: item.isToday ? .black : .semibold, design: .rounded))
                                    .foregroundStyle(item.isToday ? .white : (item.isFriday ? .red : .black))
                                    .frame(width: 22, height: 22)
                                    .background(item.isToday ? Color.blue : Color.white.opacity(0.45), in: Circle())
                            }
                        }
                    }
                }

                Spacer(minLength: 2)

                WidgetCatBlob(showPinkBow: true)
                    .frame(width: 82, height: 82)
            }
            .padding(14)
            .containerBackground(for: .widget) {
                LinearGradient(
                    colors: [Color(red: 0.78, green: 0.90, blue: 1.0), Color(red: 0.98, green: 0.90, blue: 0.95)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }

        default: // systemSmall
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text("CatCal")
                        .font(.caption2.weight(.black))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(.ultraThinMaterial, in: Capsule())
                    Spacer()
                    WidgetCatBlob(showPinkBow: true)
                        .frame(width: 42, height: 42)
                }

                Spacer()

                Text(entry.jalaliDay)
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundStyle(entry.isFriday ? Color.red : Color.black)

                Text("\(entry.jalaliMonth) \(entry.jalaliYear)")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.black.opacity(0.85))

                Text(entry.gregorianShort)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.black.opacity(0.55))
            }
            .padding(13)
            .containerBackground(for: .widget) {
                LinearGradient(
                    colors: [Color(red: 0.74, green: 0.87, blue: 1.0), Color(red: 0.95, green: 0.92, blue: 1.0)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        }
    }
}

struct CatCalDateWidget: Widget {
    let kind: String = "CatCalDateWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CatCalDateProvider()) { entry in
            CatCalDateWidgetView(entry: entry)
        }
        .configurationDisplayName("CatCal • تقویم شمسی")
        .description("تاریخ شمسی، هفته و گربه پاستلی روی لاک‌اسکرین و هوم‌اسکرین")
        .supportedFamilies([.accessoryInline, .accessoryCircular, .accessoryRectangular, .systemSmall, .systemMedium])
    }
}

// ============================================================================
// MARK: - 2. Tabriz Metro Line 1 Live Countdown Widget
// ============================================================================

struct CatCalMetroEntry: TimelineEntry {
    let date: Date
    let stationFa: String
    let nextToNoor: String
    let nextToEylGoli: String
    let isHolidayMode: Bool
}

struct CatCalMetroProvider: TimelineProvider {
    func placeholder(in context: Context) -> CatCalMetroEntry { makeEntry(for: Date()) }
    func getSnapshot(in context: Context, completion: @escaping (CatCalMetroEntry) -> Void) { completion(makeEntry(for: Date())) }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CatCalMetroEntry>) -> Void) {
        let now = Date()
        var entries: [CatCalMetroEntry] = []
        // Generate smart entries every 10 minutes for the next 3 hours
        for step in 0..<18 {
            if let t = Calendar.current.date(byAdding: .minute, value: step * 10, to: now) {
                entries.append(makeEntry(for: t))
            }
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func makeEntry(for date: Date) -> CatCalMetroEntry {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Asia/Tehran") ?? .current
        let comps = cal.dateComponents([.hour, .minute, .weekday], from: date)
        let nowMin = (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
        let isFriday = (comps.weekday == 6)

        // Abrasan (index 7): +14 min from Eyl Goli; +21 min from Noor
        let headway = isFriday ? 16 : 15
        let firstToNoor = (isFriday ? 7 * 60 + 30 : 5 * 60 + 55) + 14
        let lastToNoor  = (isFriday ? 20 * 60 + 18 : 20 * 60 + 40) + 14
        let firstToEyl  = (isFriday ? 7 * 60 + 40 : 6 * 60 + 15) + 21
        let lastToEyl   = (isFriday ? 20 * 60 + 44 : 21 * 60 + 15) + 21

        return CatCalMetroEntry(
            date: date,
            stationFa: "آبرسان",
            nextToNoor: nextTime(now: nowMin, first: firstToNoor, last: lastToNoor, step: headway),
            nextToEylGoli: nextTime(now: nowMin, first: firstToEyl, last: lastToEyl, step: headway),
            isHolidayMode: isFriday
        )
    }

    private func nextTime(now: Int, first: Int, last: Int, step: Int) -> String {
        if now > last { return "پایان" }
        var t = first
        while t < now { t += step }
        if t > last { return "پایان" }
        let str = String(format: "%02d:%02d", t / 60, t % 60)
        return WidgetPersianHelper.toPersianDigits(str)
    }
}

struct CatCalMetroWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: CatCalMetroEntry

    var body: some View {
        switch family {
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text("🚇 مترو تبریز • \(entry.stationFa)")
                    .font(.caption.weight(.black))
                Text("به نور: \(entry.nextToNoor)  |  ائل‌گلی: \(entry.nextToEylGoli)")
                    .font(.caption2.weight(.semibold))
            }
            .containerBackground(.clear, for: .widget)
        default:
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("مترو تبریز", systemImage: "tram.fill")
                        .font(.caption.weight(.black))
                        .foregroundStyle(.black)
                    Spacer()
                    Text(entry.stationFa)
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(.ultraThinMaterial, in: Capsule())
                }

                Spacer(minLength: 2)

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("به نور")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.black.opacity(0.6))
                        Text(entry.nextToNoor)
                            .font(.title3.weight(.black))
                            .foregroundStyle(.blue)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("به ائل گؤلی")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.black.opacity(0.6))
                        Text(entry.nextToEylGoli)
                            .font(.title3.weight(.black))
                            .foregroundStyle(.purple)
                    }
                }
            }
            .padding(14)
            .containerBackground(for: .widget) {
                LinearGradient(
                    colors: [Color(red: 0.88, green: 0.97, blue: 0.72), Color(red: 0.71, green: 0.85, blue: 1.0)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        }
    }
}

struct CatCalMetroWidget: Widget {
    let kind: String = "CatCalMetroWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CatCalMetroProvider()) { entry in
            CatCalMetroWidgetView(entry: entry)
        }
        .configurationDisplayName("مترو تبریز • خط ۱")
        .description("نمایش زنده ساعت حرکت قطار بعدی مترو تبریز")
        .supportedFamilies([.accessoryRectangular, .systemSmall, .systemMedium])
    }
}

// ============================================================================
// MARK: - 3. Nowruz / Holiday Countdown Widget
// ============================================================================

struct CatCalCountdownEntry: TimelineEntry {
    let date: Date
    let daysUntilNowruz: String
    let nextYearFa: String
}

struct CatCalCountdownProvider: TimelineProvider {
    func placeholder(in context: Context) -> CatCalCountdownEntry { makeEntry(for: Date()) }
    func getSnapshot(in context: Context, completion: @escaping (CatCalCountdownEntry) -> Void) { completion(makeEntry(for: Date())) }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CatCalCountdownEntry>) -> Void) {
        let now = Date()
        let cal = WidgetPersianHelper.persianCal
        let nextMidnight = cal.startOfDay(for: cal.date(byAdding: .day, value: 1, to: now) ?? now.addingTimeInterval(3600))
        completion(Timeline(entries: [makeEntry(for: now)], policy: .after(nextMidnight)))
    }

    private func makeEntry(for date: Date) -> CatCalCountdownEntry {
        let cal = WidgetPersianHelper.persianCal
        let curYear = cal.component(.year, from: date)
        let targetYear = curYear + 1
        var c = DateComponents()
        c.year = targetYear
        c.month = 1
        c.day = 1
        let targetDate = cal.date(from: c) ?? date
        let days = max(0, cal.dateComponents([.day], from: cal.startOfDay(for: date), to: cal.startOfDay(for: targetDate)).day ?? 0)
        return CatCalCountdownEntry(
            date: date,
            daysUntilNowruz: WidgetPersianHelper.toPersianDigits("\(days)"),
            nextYearFa: WidgetPersianHelper.toPersianDigits("\(targetYear)")
        )
    }
}

struct CatCalCountdownWidgetView: View {
    let entry: CatCalCountdownEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("تا نوروز \(entry.nextYearFa)")
                    .font(.caption2.weight(.black))
                    .foregroundStyle(.black.opacity(0.75))
                Spacer()
                WidgetCatBlob(bodyColor: Color(red: 1.0, green: 0.89, blue: 0.93), showPinkBow: true)
                    .frame(width: 40, height: 40)
            }
            Spacer()
            Text(entry.daysUntilNowruz)
                .font(.system(size: 38, weight: .black, design: .rounded))
                .foregroundStyle(.black)
            Text("روز باقی‌مانده 🌸")
                .font(.caption.weight(.bold))
                .foregroundStyle(.black.opacity(0.7))
        }
        .padding(14)
        .containerBackground(for: .widget) {
            LinearGradient(
                colors: [Color(red: 1.0, green: 0.89, blue: 0.93), Color(red: 1.0, green: 0.96, blue: 0.84)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

struct CatCalCountdownWidget: Widget {
    let kind: String = "CatCalCountdownWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CatCalCountdownProvider()) { entry in
            CatCalCountdownWidgetView(entry: entry)
        }
        .configurationDisplayName("شمارش معکوس نوروز")
        .description("روزشمار سال نو شمسی با گربه پاستلی")
        .supportedFamilies([.systemSmall])
    }
}

// MARK: - Widget Bundle

@main
struct CatCalWidgetsBundle: WidgetBundle {
    var body: some Widget {
        CatCalDateWidget()
        CatCalMetroWidget()
        CatCalCountdownWidget()
    }
}
