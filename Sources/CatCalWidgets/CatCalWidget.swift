import WidgetKit
import SwiftUI

struct CatCalWidgetEntry: TimelineEntry {
    let date: Date
    let jalaliDay: String
    let jalaliMonth: String
    let jalaliYear: String
    let gregorianShort: String
    let isFriday: Bool
}

struct CatCalWidgetProvider: TimelineProvider {
    private let persianCal: Calendar = {
        var c = Calendar(identifier: .persian)
        c.timeZone = TimeZone(identifier: "Asia/Tehran") ?? .current
        return c
    }()

    private let monthNamesFa = [
        "فروردین", "اردیبهشت", "خرداد", "تیر", "مرداد", "شهریور",
        "مهر", "آبان", "آذر", "دی", "بهمن", "اسفند"
    ]

    func placeholder(in context: Context) -> CatCalWidgetEntry {
        makeEntry(for: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (CatCalWidgetEntry) -> Void) {
        completion(makeEntry(for: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CatCalWidgetEntry>) -> Void) {
        let now = Date()
        let entry = makeEntry(for: now)
        let nextMidnight = persianCal.startOfDay(for: persianCal.date(byAdding: .day, value: 1, to: now) ?? now.addingTimeInterval(3600))
        completion(Timeline(entries: [entry], policy: .after(nextMidnight)))
    }

    private func makeEntry(for date: Date) -> CatCalWidgetEntry {
        let comps = persianCal.dateComponents([.year, .month, .day, .weekday], from: date)
        let day = comps.day ?? 1
        let month = max(1, min(12, comps.month ?? 1))
        let year = comps.year ?? 1405
        let isFri = (comps.weekday == 6)

        let df = DateFormatter()
        df.calendar = Calendar(identifier: .gregorian)
        df.locale = Locale(identifier: "en_US")
        df.dateFormat = "d MMM"

        return CatCalWidgetEntry(
            date: date,
            jalaliDay: toPersianDigits("\(day)"),
            jalaliMonth: monthNamesFa[month - 1],
            jalaliYear: toPersianDigits("\(year)"),
            gregorianShort: df.string(from: date),
            isFriday: isFri
        )
    }

    private func toPersianDigits(_ s: String) -> String {
        let map = ["۰","۱","۲","۳","۴","۵","۶","۷","۸","۹"]
        return String(s.map { ch in
            if let a = ch.asciiValue, a >= 48 && a <= 57 { return Character(map[Int(a - 48)]) }
            return ch
        })
    }
}

struct CatCalWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: CatCalWidgetEntry

    var body: some View {
        switch family {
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

        default:
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.71, green: 0.85, blue: 1.0), Color(red: 0.96, green: 0.93, blue: 1.0)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("CatCal")
                            .font(.caption2.weight(.black))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(.ultraThinMaterial, in: Capsule())
                        Spacer()
                        Text("🐾")
                    }

                    Spacer()

                    Text(entry.jalaliDay)
                        .font(.system(size: 38, weight: .black, design: .rounded))
                        .foregroundStyle(entry.isFriday ? Color.red : Color.black)

                    Text("\(entry.jalaliMonth) \(entry.jalaliYear)")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.black.opacity(0.85))

                    Text(entry.gregorianShort)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.black.opacity(0.55))
                }
                .padding(14)
            }
            .containerBackground(.fill.tertiary, for: .widget)
        }
    }
}

@main
struct CatCalWidgetsBundle: WidgetBundle {
    var body: some Widget {
        CatCalDateWidget()
    }
}

struct CatCalDateWidget: Widget {
    let kind: String = "CatCalDateWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CatCalWidgetProvider()) { entry in
            CatCalWidgetView(entry: entry)
        }
        .configurationDisplayName("CatCal • تقویم شمسی")
        .description("نمایش تاریخ شمسی روی لاک‌اسکرین و هوم‌اسکرین")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .systemSmall, .systemMedium])
    }
}
