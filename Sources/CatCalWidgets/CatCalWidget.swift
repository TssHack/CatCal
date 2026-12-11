import WidgetKit
import SwiftUI

// MARK: - Unified CatCal Widget Ecosystem Shared Engine

private enum WidgetEcosystem {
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

    static func seasonInfo(for date: Date) -> (nameFa: String, emoji: String, accent: Color) {
        let m = persianCal.component(.month, from: date)
        switch m {
        case 1...3:  return ("بهار", "🌸", Color(red: 1.0, green: 0.71, blue: 0.81))
        case 4...6:  return ("تابستان", "🍃", Color(red: 0.35, green: 0.78, blue: 0.56))
        case 7...9:  return ("پاییز", "🍁", Color(red: 0.91, green: 0.45, blue: 0.22))
        default:     return ("زمستان", "❄️", Color(red: 0.45, green: 0.73, blue: 1.0))
        }
    }

    static func daysUntilNowruz(from date: Date) -> (days: Int, nextYear: Int) {
        let curYear = persianCal.component(.year, from: date)
        let targetYear = curYear + 1
        var c = DateComponents(year: targetYear, month: 1, day: 1)
        let target = persianCal.date(from: c) ?? date
        let days = max(0, persianCal.dateComponents([.day], from: persianCal.startOfDay(for: date), to: persianCal.startOfDay(for: target)).day ?? 0)
        return (days, targetYear)
    }

    static func daysUntilChristmas(from date: Date) -> Int {
        var g = Calendar(identifier: .gregorian)
        g.timeZone = TimeZone(identifier: "Asia/Tehran") ?? .current
        let curYear = g.component(.year, from: date)
        var target = g.date(from: DateComponents(year: curYear, month: 12, day: 25)) ?? date
        if g.startOfDay(for: target) < g.startOfDay(for: date) {
            target = g.date(from: DateComponents(year: curYear + 1, month: 12, day: 25)) ?? date
        }
        return max(0, g.dateComponents([.day], from: g.startOfDay(for: date), to: g.startOfDay(for: target)).day ?? 0)
    }

    static func nextMetroTimes(for date: Date) -> (toNoor: String, toEylGoli: String, minToNoor: Int?) {
        var g = Calendar(identifier: .gregorian)
        g.timeZone = TimeZone(identifier: "Asia/Tehran") ?? .current
        let comps = g.dateComponents([.hour, .minute, .weekday], from: date)
        let nowMin = (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
        let isFriday = (comps.weekday == 6)

        // Abrasan (index 7): +14m from Eyl Goli; +21m from Noor
        let step = isFriday ? 16 : 15
        let firstNoor = (isFriday ? 7 * 60 + 30 : 5 * 60 + 55) + 14
        let lastNoor  = (isFriday ? 20 * 60 + 18 : 20 * 60 + 40) + 14
        let firstEyl  = (isFriday ? 7 * 60 + 40 : 6 * 60 + 15) + 21
        let lastEyl   = (isFriday ? 20 * 60 + 44 : 21 * 60 + 15) + 21

        let nMin = findNext(now: nowMin, first: firstNoor, last: lastNoor, step: step)
        let eMin = findNext(now: nowMin, first: firstEyl, last: lastEyl, step: step)

        let nStr = nMin.map { toPersianDigits(String(format: "%02d:%02d", $0 / 60, $0 % 60)) } ?? "پایان"
        let eStr = eMin.map { toPersianDigits(String(format: "%02d:%02d", $0 / 60, $0 % 60)) } ?? "پایان"
        return (nStr, eStr, nMin.map { max(0, $0 - nowMin) })
    }

    private static func findNext(now: Int, first: Int, last: Int, step: Int) -> Int? {
        if now > last { return nil }
        var t = first
        while t < now { t += step }
        return t <= last ? t : nil
    }
}

/// Adaptive Pastel Cat-Blob Canvas for Widgets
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

            let blush = Color(red: 1.0, green: 0.56, blue: 0.69, opacity: 0.45)
            ctx.fill(Path(ellipseIn: CGRect(x: -64, y: -44, width: 38, height: 22)), with: .color(blush))
            ctx.fill(Path(ellipseIn: CGRect(x: 28, y: -44, width: 38, height: 22)), with: .color(blush))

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
// MARK: - 1. Persian Calendar Widget (Lock Screen + Home Screen)
// ============================================================================

struct CatCalDateEntry: TimelineEntry {
    let date: Date
    let jalaliDay: String
    let jalaliMonth: String
    let jalaliYear: String
    let weekDays: [(label: String, dayNum: String, isToday: Bool, isFriday: Bool)]
    let gregorianShort: String
    let isFriday: Bool
}

struct CatCalDateProvider: TimelineProvider {
    func placeholder(in context: Context) -> CatCalDateEntry { makeEntry(for: Date()) }
    func getSnapshot(in context: Context, completion: @escaping (CatCalDateEntry) -> Void) { completion(makeEntry(for: Date())) }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CatCalDateEntry>) -> Void) {
        let now = Date()
        let cal = WidgetEcosystem.persianCal
        let nextMidnight = cal.startOfDay(for: cal.date(byAdding: .day, value: 1, to: now) ?? now.addingTimeInterval(3600))
        completion(Timeline(entries: [makeEntry(for: now)], policy: .after(nextMidnight)))
    }

    private func makeEntry(for date: Date) -> CatCalDateEntry {
        let cal = WidgetEcosystem.persianCal
        let comps = cal.dateComponents([.year, .month, .day, .weekday], from: date)
        let day = comps.day ?? 1
        let month = max(1, min(12, comps.month ?? 1))
        let year = comps.year ?? 1405
        let satIdx = ((comps.weekday ?? 7) % 7)

        let startOfWeek = cal.date(byAdding: .day, value: -satIdx, to: date) ?? date
        var strip: [(String, String, Bool, Bool)] = []
        for i in 0..<7 {
            let d = cal.date(byAdding: .day, value: i, to: startOfWeek) ?? date
            strip.append((
                WidgetEcosystem.weekdayShortFa[i],
                WidgetEcosystem.toPersianDigits("\(cal.component(.day, from: d))"),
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
            jalaliDay: WidgetEcosystem.toPersianDigits("\(day)"),
            jalaliMonth: WidgetEcosystem.monthNamesFa[month - 1],
            jalaliYear: WidgetEcosystem.toPersianDigits("\(year)"),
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
                            .background(.thinMaterial, in: Capsule())
                        if entry.isFriday {
                            Text("جمعه")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.red)
                        }
                    }

                    Text("\(entry.jalaliDay) \(entry.jalaliMonth)")
                        .font(.title2.weight(.black))
                        .foregroundStyle(entry.isFriday ? Color.red : Color.primary)

                    Text("\(entry.jalaliYear) • \(entry.gregorianShort)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)

                    Spacer(minLength: 4)

                    HStack(spacing: 4) {
                        ForEach(0..<entry.weekDays.count, id: \.self) { i in
                            let item = entry.weekDays[i]
                            VStack(spacing: 2) {
                                Text(item.label)
                                    .font(.system(size: 8.5, weight: .bold))
                                    .foregroundStyle(item.isFriday ? .red : .secondary)
                                Text(item.dayNum)
                                    .font(.system(size: 11, weight: item.isToday ? .black : .semibold, design: .rounded))
                                    .foregroundStyle(item.isToday ? .white : (item.isFriday ? .red : .primary))
                                    .frame(width: 22, height: 22)
                                    .background(item.isToday ? Color.accentColor : Color.primary.opacity(0.08), in: Circle())
                            }
                        }
                    }
                }

                Spacer(minLength: 2)
                WidgetCatBlob(showPinkBow: true)
                    .frame(width: 80, height: 80)
            }
            .padding(14)
            .containerBackground(.fill.tertiary, for: .widget)

        default:
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text("CatCal")
                        .font(.caption2.weight(.black))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(.thinMaterial, in: Capsule())
                    Spacer()
                    WidgetCatBlob(showPinkBow: true)
                        .frame(width: 40, height: 40)
                }
                Spacer()
                Text(entry.jalaliDay)
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundStyle(entry.isFriday ? Color.red : Color.primary)
                Text("\(entry.jalaliMonth) \(entry.jalaliYear)")
                    .font(.subheadline.weight(.bold))
                Text(entry.gregorianShort)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(13)
            .containerBackground(.fill.tertiary, for: .widget)
        }
    }
}

struct CatCalDateWidget: Widget {
    let kind = "CatCalDateWidget"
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
// MARK: - 2. Tabriz Metro Line 1 Widget (Lock Screen Circular/Rect + Home)
// ============================================================================

struct CatCalMetroEntry: TimelineEntry {
    let date: Date
    let nextToNoor: String
    let nextToEylGoli: String
    let minToNoor: Int?
}

struct CatCalMetroProvider: TimelineProvider {
    func placeholder(in context: Context) -> CatCalMetroEntry { makeEntry(for: Date()) }
    func getSnapshot(in context: Context, completion: @escaping (CatCalMetroEntry) -> Void) { completion(makeEntry(for: Date())) }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CatCalMetroEntry>) -> Void) {
        let now = Date()
        let entries = (0..<18).compactMap { step -> CatCalMetroEntry? in
            guard let t = Calendar.current.date(byAdding: .minute, value: step * 10, to: now) else { return nil }
            return makeEntry(for: t)
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func makeEntry(for date: Date) -> CatCalMetroEntry {
        let m = WidgetEcosystem.nextMetroTimes(for: date)
        return CatCalMetroEntry(date: date, nextToNoor: m.toNoor, nextToEylGoli: m.toEylGoli, minToNoor: m.minToNoor)
    }
}

struct CatCalMetroWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: CatCalMetroEntry

    var body: some View {
        switch family {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 1) {
                    Image(systemName: "tram.fill")
                        .font(.caption2)
                    Text(entry.minToNoor.map { "\(WidgetEcosystem.toPersianDigits("\($0)"))م" } ?? "—")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                }
            }
            .containerBackground(.clear, for: .widget)

        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text("🚇 مترو تبریز • آبرسان")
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
                    Spacer()
                    Text("آبرسان")
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(.thinMaterial, in: Capsule())
                }
                Spacer(minLength: 2)
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("به نور")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.secondary)
                        Text(entry.nextToNoor)
                            .font(.title3.weight(.black))
                            .foregroundStyle(Color.accentColor)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("به ائل گؤلی")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.secondary)
                        Text(entry.nextToEylGoli)
                            .font(.title3.weight(.black))
                            .foregroundStyle(.purple)
                    }
                }
            }
            .padding(14)
            .containerBackground(.fill.tertiary, for: .widget)
        }
    }
}

struct CatCalMetroWidget: Widget {
    let kind = "CatCalMetroWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CatCalMetroProvider()) { entry in
            CatCalMetroWidgetView(entry: entry)
        }
        .configurationDisplayName("مترو تبریز • خط ۱")
        .description("ساعت حرکت قطار بعدی مترو تبریز روی لاک‌اسکرین و هوم‌اسکرین")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .systemSmall, .systemMedium])
    }
}

// ============================================================================
// MARK: - 3. Nowruz & Christmas Dual Countdown Widget
// ============================================================================

struct CatCalCountdownEntry: TimelineEntry {
    let date: Date
    let nowruzDays: String
    let nextYearFa: String
    let xmasDays: String
}

struct CatCalCountdownProvider: TimelineProvider {
    func placeholder(in context: Context) -> CatCalCountdownEntry { makeEntry(for: Date()) }
    func getSnapshot(in context: Context, completion: @escaping (CatCalCountdownEntry) -> Void) { completion(makeEntry(for: Date())) }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CatCalCountdownEntry>) -> Void) {
        let now = Date()
        let cal = WidgetEcosystem.persianCal
        let nextMidnight = cal.startOfDay(for: cal.date(byAdding: .day, value: 1, to: now) ?? now.addingTimeInterval(3600))
        completion(Timeline(entries: [makeEntry(for: now)], policy: .after(nextMidnight)))
    }

    private func makeEntry(for date: Date) -> CatCalCountdownEntry {
        let nw = WidgetEcosystem.daysUntilNowruz(from: date)
        let xm = WidgetEcosystem.daysUntilChristmas(from: date)
        return CatCalCountdownEntry(
            date: date,
            nowruzDays: WidgetEcosystem.toPersianDigits("\(nw.days)"),
            nextYearFa: WidgetEcosystem.toPersianDigits("\(nw.nextYear)"),
            xmasDays: WidgetEcosystem.toPersianDigits("\(xm)")
        )
    }
}

struct CatCalCountdownWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: CatCalCountdownEntry

    var body: some View {
        switch family {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 0) {
                    Text("🌸")
                        .font(.caption2)
                    Text(entry.nowruzDays)
                        .font(.system(size: 16, weight: .black, design: .rounded))
                }
            }
            .containerBackground(.clear, for: .widget)

        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text("🌸 نوروز \(entry.nextYearFa): \(entry.nowruzDays) روز")
                    .font(.caption.weight(.black))
                Text("🎄 کریسمس: \(entry.xmasDays) روز")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .containerBackground(.clear, for: .widget)

        case .systemMedium:
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("🌸 تا نوروز \(entry.nextYearFa)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                    Text("\(entry.nowruzDays) روز")
                        .font(.title2.weight(.black))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))

                VStack(alignment: .leading, spacing: 4) {
                    Text("🎄 تا کریسمس")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                    Text("\(entry.xmasDays) روز")
                        .font(.title2.weight(.black))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
            }
            .padding(12)
            .containerBackground(.fill.tertiary, for: .widget)

        default:
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("تا نوروز \(entry.nextYearFa)")
                        .font(.caption2.weight(.black))
                        .foregroundStyle(.secondary)
                    Spacer()
                    WidgetCatBlob(bodyColor: Color(red: 1.0, green: 0.89, blue: 0.93), showPinkBow: true)
                        .frame(width: 38, height: 38)
                }
                Spacer()
                Text(entry.nowruzDays)
                    .font(.system(size: 36, weight: .black, design: .rounded))
                Text("روز باقی‌مانده 🌸")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
            }
            .padding(13)
            .containerBackground(.fill.tertiary, for: .widget)
        }
    }
}

struct CatCalCountdownWidget: Widget {
    let kind = "CatCalCountdownWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CatCalCountdownProvider()) { entry in
            CatCalCountdownWidgetView(entry: entry)
        }
        .configurationDisplayName("روزشمار نوروز و کریسمس")
        .description("شمارش معکوس زنده نوروز و کریسمس روی لاک‌اسکرین و هوم‌اسکرین")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .systemSmall, .systemMedium])
    }
}

// ============================================================================
// MARK: - 4. Seasonal Cat-Blob Widget
// ============================================================================

struct CatCalSeasonEntry: TimelineEntry {
    let date: Date
    let seasonName: String
    let emoji: String
    let accent: Color
    let dayOfYear: Int
}

struct CatCalSeasonProvider: TimelineProvider {
    func placeholder(in context: Context) -> CatCalSeasonEntry { makeEntry(for: Date()) }
    func getSnapshot(in context: Context, completion: @escaping (CatCalSeasonEntry) -> Void) { completion(makeEntry(for: Date())) }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CatCalSeasonEntry>) -> Void) {
        let now = Date()
        let next = Calendar.current.date(byAdding: .hour, value: 6, to: now) ?? now.addingTimeInterval(3600)
        completion(Timeline(entries: [makeEntry(for: now)], policy: .after(next)))
    }

    private func makeEntry(for date: Date) -> CatCalSeasonEntry {
        let info = WidgetEcosystem.seasonInfo(for: date)
        let doy = WidgetEcosystem.persianCal.ordinality(of: .day, in: .year, for: date) ?? 1
        return CatCalSeasonEntry(date: date, seasonName: info.nameFa, emoji: info.emoji, accent: info.accent, dayOfYear: doy)
    }
}

struct CatCalSeasonWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: CatCalSeasonEntry

    var body: some View {
        let pct = min(100, Int(round(Double(entry.dayOfYear) / 365.0 * 100.0)))

        switch family {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 0) {
                    Text(entry.emoji).font(.caption)
                    Text("\(WidgetEcosystem.toPersianDigits("\(pct)"))%")
                        .font(.system(size: 12, weight: .black, design: .rounded))
                }
            }
            .containerBackground(.clear, for: .widget)

        default:
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("\(entry.emoji) فصل \(entry.seasonName)")
                        .font(.caption.weight(.black))
                    Spacer()
                }
                Spacer()
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(WidgetEcosystem.toPersianDigits("\(pct)"))%")
                            .font(.title2.weight(.black))
                        Text("از سال گذشته")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    WidgetCatBlob(bodyColor: entry.accent, showPinkBow: false)
                        .frame(width: 48, height: 48)
                }
            }
            .padding(13)
            .containerBackground(.fill.tertiary, for: .widget)
        }
    }
}

struct CatCalSeasonWidget: Widget {
    let kind = "CatCalSeasonWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CatCalSeasonProvider()) { entry in
            CatCalSeasonWidgetView(entry: entry)
        }
        .configurationDisplayName("فصل و پیشرفت سال")
        .description("نمایش فصل جاری و درصد سپری‌شده از سال شمسی")
        .supportedFamilies([.accessoryCircular, .systemSmall])
    }
}

// ============================================================================
// MARK: - 5. Unified Super-App Summary Widget (Date + Metro + Countdowns)
// ============================================================================

struct CatCalSummaryEntry: TimelineEntry {
    let date: Date
    let jalaliFull: String
    let metroNoor: String
    let nowruzDays: String
    let xmasDays: String
}

struct CatCalSummaryProvider: TimelineProvider {
    func placeholder(in context: Context) -> CatCalSummaryEntry { makeEntry(for: Date()) }
    func getSnapshot(in context: Context, completion: @escaping (CatCalSummaryEntry) -> Void) { completion(makeEntry(for: Date())) }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CatCalSummaryEntry>) -> Void) {
        let now = Date()
        let entries = (0..<12).compactMap { step -> CatCalSummaryEntry? in
            guard let t = Calendar.current.date(byAdding: .minute, value: step * 15, to: now) else { return nil }
            return makeEntry(for: t)
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func makeEntry(for date: Date) -> CatCalSummaryEntry {
        let cal = WidgetEcosystem.persianCal
        let c = cal.dateComponents([.year, .month, .day], from: date)
        let d = WidgetEcosystem.toPersianDigits("\(c.day ?? 1)")
        let m = WidgetEcosystem.monthNamesFa[max(0, min(11, (c.month ?? 1) - 1))]
        let y = WidgetEcosystem.toPersianDigits("\(c.year ?? 1405)")
        let metro = WidgetEcosystem.nextMetroTimes(for: date)
        let nw = WidgetEcosystem.daysUntilNowruz(from: date)
        let xm = WidgetEcosystem.daysUntilChristmas(from: date)
        return CatCalSummaryEntry(
            date: date,
            jalaliFull: "\(d) \(m) \(y)",
            metroNoor: metro.toNoor,
            nowruzDays: WidgetEcosystem.toPersianDigits("\(nw.days)"),
            xmasDays: WidgetEcosystem.toPersianDigits("\(xm)")
        )
    }
}

struct CatCalSummaryWidgetView: View {
    let entry: CatCalSummaryEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("CatCal Ecosystem")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.secondary)
                    Text(entry.jalaliFull)
                        .font(.headline.weight(.black))
                }
                Spacer()
                WidgetCatBlob(showPinkBow: true)
                    .frame(width: 44, height: 44)
            }

            HStack(spacing: 8) {
                summaryChip(icon: "tram.fill", title: "مترو نور", value: entry.metroNoor)
                summaryChip(icon: "sparkles", title: "نوروز", value: "\(entry.nowruzDays) روز")
                summaryChip(icon: "gift.fill", title: "کریسمس", value: "\(entry.xmasDays) روز")
            }
        }
        .padding(14)
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private func summaryChip(icon: String, title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Label(title, systemImage: icon)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.caption.weight(.black))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}

struct CatCalSummaryWidget: Widget {
    let kind = "CatCalSummaryWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CatCalSummaryProvider()) { entry in
            CatCalSummaryWidgetView(entry: entry)
        }
        .configurationDisplayName("داشبورد یکپارچه CatCal")
        .description("تقویم شمسی، مترو تبریز و روزشمارها در یک ویجت")
        .supportedFamilies([.systemMedium])
    }
}

// MARK: - Unified 5-Widget Bundle

@main
struct CatCalWidgetsBundle: WidgetBundle {
    var body: some Widget {
        CatCalDateWidget()
        CatCalMetroWidget()
        CatCalCountdownWidget()
        CatCalSeasonWidget()
        CatCalSummaryWidget()
    }
}
