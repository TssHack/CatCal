import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct CustomCountdown: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var emoji: String
    var targetDate: Date
    var catColor: CatBlobColor
}

struct CountdownsView: View {
    @EnvironmentObject private var settings: AppSettings

    @State private var now: Date = Date()
    @State private var customCountdowns: [CustomCountdown] = {
        guard let data = UserDefaults.standard.data(forKey: "catcal_custom_countdowns_v1"),
              let decoded = try? JSONDecoder().decode([CustomCountdown].self, from: data) else {
            return []
        }
        return decoded
    }()
    @State private var showAddSheet = false
    @State private var newTitle = ""
    @State private var newEmoji = "🎯"
    @State private var newDate = Calendar.current.date(byAdding: .day, value: 14, to: Date()) ?? Date()
    @State private var newColor: CatBlobColor = .skyBlue

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private struct BuiltInMilestone: Identifiable {
        let id: String
        let titleFa: String
        let titleEn: String
        let emoji: String
        let targetDate: Date
        let catColor: CatBlobColor
        let accessory: CatBlobAccessory
    }

    private func builtInMilestones(from date: Date) -> [BuiltInMilestone] {
        [
            BuiltInMilestone(
                id: "nowruz",
                titleFa: "عید نوروز",
                titleEn: "Nowruz (Persian New Year)",
                emoji: "🌸",
                targetDate: nextJalaliDate(month: 1, day: 1, from: date),
                catColor: .lime,
                accessory: .crown
            ),
            BuiltInMilestone(
                id: "christmas",
                titleFa: "کریسمس",
                titleEn: "Christmas Day",
                emoji: "🎄",
                targetDate: nextGregorianDate(month: 12, day: 25, from: date),
                catColor: .skyBlue,
                accessory: .partyHat
            ),
            BuiltInMilestone(
                id: "yalda",
                titleFa: "شب یلدا (چله)",
                titleEn: "Yalda Night",
                emoji: "🍉",
                targetDate: nextJalaliDate(month: 9, day: 30, from: date),
                catColor: .babyPink,
                accessory: .pinkBow
            ),
            BuiltInMilestone(
                id: "newyear",
                titleFa: "سال نو میلادی",
                titleEn: "Gregorian New Year",
                emoji: "🎆",
                targetDate: nextGregorianDate(month: 1, day: 1, from: date),
                catColor: .lilac,
                accessory: .purpleBow
            ),
            BuiltInMilestone(
                id: "sepand",
                titleFa: "سپندارمذگان (روز عشق ایرانی)",
                titleEn: "Sepandarmazgan (Persian Love Day)",
                emoji: "💖",
                targetDate: nextJalaliDate(month: 11, day: 29, from: date),
                catColor: .butterCream,
                accessory: .pinkBow
            )
        ].sorted { $0.targetDate < $1.targetDate }
    }

    var body: some View {
        let lang = settings.language
        let milestones = builtInMilestones(from: now)

        ZStack {
            PastelGlassBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Featured Nearest Milestone Hero Card
                    if let first = milestones.first {
                        let comps = countdownComponents(to: first.targetDate, from: now)
                        VStack(spacing: 14) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(lang == .fa ? "نزدیک‌ترین مناسبت بزرگ" : "Next Major Milestone")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(.secondary)
                                    Text("\(first.emoji) \(lang == .fa ? first.titleFa : first.titleEn)")
                                        .font(.title2.weight(.black))
                                    Text(JalaliCalendarEngine.formattedJalaliFull(first.targetDate, lang: lang))
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                CatBlobView(
                                    catColor: first.catColor,
                                    expression: .excited,
                                    accessory: first.accessory
                                )
                                .frame(width: 78, height: 78)
                            }

                            HStack(spacing: 8) {
                                timeBox(value: comps.days, label: lang == .fa ? "روز" : "Days", lang: lang)
                                timeBox(value: comps.hours, label: lang == .fa ? "ساعت" : "Hrs", lang: lang)
                                timeBox(value: comps.minutes, label: lang == .fa ? "دقیقه" : "Min", lang: lang)
                                timeBox(value: comps.seconds, label: lang == .fa ? "ثانیه" : "Sec", lang: lang)
                            }
                        }
                        .liquidGlassCard(tint: first.catColor.color, cornerRadius: 26, padding: 18)
                    }

                    // Custom User Countdowns
                    if !customCountdowns.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(lang == .fa ? "روزشمارهای شخصی شما" : "Your Custom Countdowns")
                                .font(.subheadline.weight(.black))
                                .padding(.horizontal, 4)

                            ForEach(customCountdowns) { item in
                                let comps = countdownComponents(to: item.targetDate, from: now)
                                HStack(spacing: 12) {
                                    Text(item.emoji)
                                        .font(.title2)
                                        .frame(width: 44, height: 44)
                                        .background(item.catColor.color.opacity(0.45), in: RoundedRectangle(cornerRadius: 14))

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.title)
                                            .font(.headline.weight(.bold))
                                        Text(JalaliCalendarEngine.formattedJalaliFull(item.targetDate, lang: lang))
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }

                                    Spacer()

                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("\(AppStrings.formatNumber(comps.days, lang: lang)) \(lang == .fa ? "روز" : "d")")
                                            .font(.headline.weight(.black))
                                            .foregroundStyle(Color.accentColor)
                                        Text(AppStrings.formatDigits(String(format: "%02d:%02d:%02d", comps.hours, comps.minutes, comps.seconds), lang: lang))
                                            .font(.caption2.monospacedDigit())
                                            .foregroundStyle(.secondary)
                                    }

                                    Button(role: .destructive) {
                                        withAnimation {
                                            customCountdowns.removeAll { $0.id == item.id }
                                            saveCustom()
                                        }
                                    } label: {
                                        Image(systemName: "trash")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .liquidGlassCard(cornerRadius: 20, padding: 14)
                            }
                        }
                    }

                    // All Built-In Milestones
                    VStack(alignment: .leading, spacing: 10) {
                        Text(lang == .fa ? "روزشمار جشن‌ها و مناسبت‌ها" : "Holidays & Festivals")
                            .font(.subheadline.weight(.black))
                            .padding(.horizontal, 4)

                        ForEach(milestones.dropFirst()) { m in
                            let comps = countdownComponents(to: m.targetDate, from: now)
                            HStack(spacing: 12) {
                                Text(m.emoji)
                                    .font(.title2)
                                    .frame(width: 44, height: 44)
                                    .background(m.catColor.color.opacity(0.45), in: RoundedRectangle(cornerRadius: 14))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(lang == .fa ? m.titleFa : m.titleEn)
                                        .font(.subheadline.weight(.bold))
                                    Text(JalaliCalendarEngine.formattedJalaliFull(m.targetDate, lang: lang))
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("\(AppStrings.formatNumber(comps.days, lang: lang)) \(lang == .fa ? "روز" : "days")")
                                        .font(.subheadline.weight(.black))
                                        .contentTransition(.numericText())
                                    Text(AppStrings.formatDigits(String(format: "%02d:%02d:%02d", comps.hours, comps.minutes, comps.seconds), lang: lang))
                                        .font(.caption2.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .liquidGlassCard(cornerRadius: 20, padding: 14)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .navigationTitle(lang == .fa ? "روزشمارها" : "Countdowns")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddSheet = true
                } label: {
                    Image(systemName: "plus")
                        .font(.subheadline.weight(.bold))
                        .padding(7)
                        .liquidGlassPill()
                }
            }
        }
        .onReceive(ticker) { d in now = d }
        .sheet(isPresented: $showAddSheet) {
            NavigationStack {
                ZStack {
                    PastelGlassBackground()
                    VStack(spacing: 14) {
                        TextField(lang == .fa ? "عنوان (مثلاً: سفر شمال یا کنکور)" : "Title (e.g., Summer Trip)", text: $newTitle)
                            .padding(12)
                            .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))

                        HStack {
                            ForEach(["🎯", "✈️", "🎓", "💍", "🎉", "🚀"], id: \.self) { em in
                                Button {
                                    newEmoji = em
                                } label: {
                                    Text(em)
                                        .font(.title2)
                                        .padding(8)
                                        .background(newEmoji == em ? Color.accentColor.opacity(0.25) : Color.clear, in: Circle())
                                }
                            }
                        }

                        DatePicker(lang == .fa ? "تاریخ هدف" : "Target Date", selection: $newDate, in: Date()..., displayedComponents: .date)
                            .environment(\.calendar, JalaliCalendarEngine.persianCalendar)
                            .environment(\.locale, lang.locale)

                        Spacer()
                    }
                    .padding(16)
                }
                .navigationTitle(lang == .fa ? "روزشمار جدید" : "New Countdown")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(AppStrings.cancel(lang)) { showAddSheet = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(AppStrings.save(lang)) {
                            let clean = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !clean.isEmpty else { return }
                            customCountdowns.insert(
                                CustomCountdown(title: clean, emoji: newEmoji, targetDate: newDate, catColor: newColor),
                                at: 0
                            )
                            saveCustom()
                            newTitle = ""
                            showAddSheet = false
                        }
                        .fontWeight(.bold)
                        .disabled(newTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
            .presentationDetents([.height(340)])
        }
    }

    private func timeBox(value: Int, label: String, lang: AppLanguage) -> some View {
        VStack(spacing: 2) {
            Text(AppStrings.formatDigits(String(format: "%02d", value), lang: lang))
                .font(.title3.weight(.black).monospacedDigit())
                .contentTransition(.numericText())
            Text(label)
                .font(.caption2.weight(.bold))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func countdownComponents(to target: Date, from now: Date) -> (days: Int, hours: Int, minutes: Int, seconds: Int) {
        let diff = max(0, Int(target.timeIntervalSince(now)))
        let d = diff / 86400
        let h = (diff % 86400) / 3600
        let m = (diff % 3600) / 60
        let s = diff % 60
        return (d, h, m, s)
    }

    private func nextJalaliDate(month: Int, day: Int, from now: Date) -> Date {
        let curYear = JalaliCalendarEngine.jalaliComponents(from: now).year
        if let d = JalaliCalendarEngine.date(fromJalaliYear: curYear, month: month, day: day), d > now {
            return d
        }
        return JalaliCalendarEngine.date(fromJalaliYear: curYear + 1, month: month, day: day) ?? now
    }

    private func nextGregorianDate(month: Int, day: Int, from now: Date) -> Date {
        let cal = JalaliCalendarEngine.gregorianCalendar
        let curYear = cal.component(.year, from: now)
        var c = DateComponents(year: curYear, month: month, day: day, hour: 0, minute: 0)
        if let d = cal.date(from: c), d > now {
            return d
        }
        c.year = curYear + 1
        return cal.date(from: c) ?? now
    }

    private func saveCustom() {
        if let data = try? JSONEncoder().encode(customCountdowns) {
            UserDefaults.standard.set(data, forKey: "catcal_custom_countdowns_v1")
        }
    }
}
