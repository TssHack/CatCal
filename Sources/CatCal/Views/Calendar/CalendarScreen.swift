import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct CalendarScreen: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var holidayStore: HolidayStore
    @EnvironmentObject private var eventStore: EventStore

    @State private var selectedDate: Date = Date()
    @State private var displayYear: Int = JalaliCalendarEngine.jalaliComponents(from: Date()).year
    @State private var displayMonth: Int = JalaliCalendarEngine.jalaliComponents(from: Date()).month
    @State private var showAddEvent = false
    @State private var showSettings = false
    @State private var showMonthPicker = false
    @State private var catMoodIndex = 0
    @State private var showSpeechBubble = false
    @State private var bobbing = false

    private let moods: [CatBlobExpression] = [.happy, .excited, .wink, .neutral]

    private func catQuote(lang: AppLanguage) -> String {
        let fa = [
            "روزت قشنگ و پاستلی! ✨",
            "یادت نره آب بخوری :3",
            "همه‌چی اوکیه، ادامه بده 🐾",
            "برات یه روز خوب آرزو دارم 💙"
        ]
        let en = [
            "have a pastel day! ✨",
            "stay hydrated :3",
            "minor setback, ill be ok 🐾",
            "good vibes only today 💙"
        ]
        return lang == .fa ? fa[catMoodIndex % fa.count] : en[catMoodIndex % en.count]
    }

    var body: some View {
        let lang = settings.language
        let holidays = holidayStore.holidays(on: selectedDate)
        let cultural = holidayStore.culturalOccasions(on: selectedDate)
        let personalEvents = eventStore.events(on: selectedDate)
        let isFriday = JalaliCalendarEngine.isFriday(selectedDate)
        let hasBirthdayToday = personalEvents.contains { $0.kind == .birthday }
        let monthPrefix = String(format: "%04d/%02d/", displayYear, displayMonth)
        let monthHolidays = holidayStore.allHolidays.filter { $0.jalali.hasPrefix(monthPrefix) }

        NavigationStack {
            ZStack {
                PastelGlassBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // 1. Liquid Glass Hero Card with Animated CatBlob Mascot
                        VStack(spacing: 10) {
                            HStack(spacing: 14) {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack(spacing: 6) {
                                        Text(
                                            settings.userName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                                ? "CatCal"
                                                : (lang == .fa ? "سلام \(settings.userName) ✨" : "Hi \(settings.userName) ✨")
                                        )
                                            .font(.caption.weight(.heavy))
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 4)
                                            .liquidGlassPill(tint: settings.mascotColor.color)

                                        if !holidays.isEmpty || isFriday {
                                            Text(AppStrings.officialHoliday(lang))
                                                .font(.caption2.weight(.bold))
                                                .foregroundStyle(CatCalPalette.holidayRed)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(CatCalPalette.holidayRed.opacity(0.14), in: Capsule())
                                        }
                                    }

                                    Text(JalaliCalendarEngine.formattedJalaliFull(selectedDate, lang: lang))
                                        .font(.title2.weight(.black))
                                        .foregroundStyle(.primary)
                                        .contentTransition(.numericText())

                                    HStack(spacing: 8) {
                                        Label(
                                            JalaliCalendarEngine.formattedGregorian(selectedDate, lang: lang),
                                            systemImage: "globe"
                                        )
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(.secondary)

                                        Text("•")
                                            .foregroundStyle(.secondary)

                                        Text(JalaliCalendarEngine.formattedHijri(selectedDate, lang: lang))
                                            .font(.caption.weight(.medium))
                                            .foregroundStyle(.secondary)
                                    }
                                }

                                Spacer(minLength: 4)

                                CatBlobView(
                                    catColor: settings.mascotColor,
                                    expression: hasBirthdayToday ? .excited : moods[catMoodIndex],
                                    accessory: hasBirthdayToday ? .partyHat : settings.mascotAccessory,
                                    onBoop: {
                                        catMoodIndex = (catMoodIndex + 1) % moods.count
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            showSpeechBubble = true
                                        }
                                    }
                                )
                                .frame(width: 84, height: 84)
                                .offset(y: bobbing ? -3 : 3)
                                .animation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true), value: bobbing)
                            }

                            if showSpeechBubble {
                                HStack {
                                    Text(catQuote(lang: lang))
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    Button {
                                        withAnimation { showSpeechBubble = false }
                                    } label: {
                                        Image(systemName: "xmark")
                                            .font(.caption2.weight(.bold))
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.white.opacity(0.45), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .transition(.scale(scale: 0.92).combined(with: .opacity))
                            }
                        }
                        .liquidGlassCard(tint: settings.mascotColor.color, cornerRadius: 26, padding: 16)

                        // 2. Liquid Glass Calendar Card with Swipe-to-Change-Month
                        VStack(spacing: 14) {
                            HStack {
                                Button {
                                    changeMonth(by: -1)
                                } label: {
                                    Image(systemName: lang == .fa ? "chevron.right" : "chevron.left")
                                        .font(.body.weight(.bold))
                                        .frame(width: 36, height: 36)
                                        .liquidGlassPill()
                                }

                                Spacer()

                                Button {
                                    showMonthPicker = true
                                } label: {
                                    HStack(spacing: 5) {
                                        Text("\(AppStrings.jalaliMonthName(displayMonth, lang: lang)) \(AppStrings.formatNumber(displayYear, lang: lang))")
                                            .font(.headline.weight(.black))
                                            .foregroundStyle(.primary)
                                        Image(systemName: "chevron.down")
                                            .font(.caption2.weight(.bold))
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .liquidGlassPill()
                                }

                                Spacer()

                                Button {
                                    changeMonth(by: 1)
                                } label: {
                                    Image(systemName: lang == .fa ? "chevron.left" : "chevron.right")
                                        .font(.body.weight(.bold))
                                        .frame(width: 36, height: 36)
                                        .liquidGlassPill()
                                }
                            }

                            MonthGridView(
                                year: displayYear,
                                month: displayMonth,
                                selectedDate: $selectedDate,
                                lang: lang
                            )
                            .id("\(displayYear)-\(displayMonth)")
                            .transition(.opacity.combined(with: .scale(scale: 0.98)))
                        }
                        .liquidGlassCard(cornerRadius: 26, padding: 16)
                        .gesture(
                            DragGesture(minimumDistance: 36)
                                .onEnded { val in
                                    let isRTL = lang == .fa
                                    if val.translation.width < -45 {
                                        changeMonth(by: isRTL ? -1 : 1)
                                    } else if val.translation.width > 45 {
                                        changeMonth(by: isRTL ? 1 : -1)
                                    }
                                }
                        )

                        // 3. Selected Day Occasions & Personal Events Card
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text(JalaliCalendarEngine.formattedJalaliFull(selectedDate, lang: lang))
                                    .font(.headline.weight(.bold))
                                Spacer()
                                Button {
                                    showAddEvent = true
                                } label: {
                                    Label(AppStrings.addEventForDay(lang), systemImage: "plus")
                                        .font(.caption.weight(.bold))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 7)
                                        .liquidGlassPill(tint: CatCalPalette.skyBlue)
                                }
                            }

                            if holidays.isEmpty && cultural.isEmpty && personalEvents.isEmpty && !isFriday {
                                HStack(spacing: 10) {
                                    CatBlobView(
                                        catColor: .lilac,
                                        expression: .sleepy,
                                        accessory: .purpleBow,
                                        interactive: false
                                    )
                                    .frame(width: 48, height: 48)

                                    Text(AppStrings.noEventsToday(lang))
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 4)
                            } else {
                                if isFriday {
                                    eventRow(
                                        icon: "sun.max.fill",
                                        tint: CatCalPalette.holidayRed,
                                        title: AppStrings.fridayWeekend(lang),
                                        badge: nil
                                    )
                                }

                                ForEach(holidays) { h in
                                    eventRow(
                                        icon: "star.fill",
                                        tint: CatCalPalette.holidayRed,
                                        title: h.localizedName(lang: lang),
                                        badge: AppStrings.officialHoliday(lang)
                                    )
                                }

                                ForEach(cultural) { c in
                                    eventRow(
                                        icon: "sparkles",
                                        tint: .purple,
                                        title: c.localizedName(lang: lang),
                                        badge: AppStrings.culturalOccasion(lang)
                                    )
                                }

                                ForEach(personalEvents) { ev in
                                    eventRow(
                                        icon: ev.kind == .birthday ? "birthday.cake.fill" : "pin.fill",
                                        tint: ev.kind == .birthday ? .pink : CatCalPalette.accentBlue,
                                        title: ev.title,
                                        badge: ev.kind == .birthday
                                            ? AppStrings.birthdayKind(lang)
                                            : AppStrings.eventKind(lang)
                                    )
                                }
                            }
                        }
                        .liquidGlassCard(cornerRadius: 24, padding: 16)

                        // 4. All Official Holidays & Cultural Occasions in Displayed Month
                        let monthCultural = CulturalOccasion.persianCulturalDefaults
                            .filter { !$0.isGregorian && $0.month == displayMonth }
                            .sorted { $0.day < $1.day }

                        if !monthHolidays.isEmpty || !monthCultural.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Label(
                                    lang == .fa
                                        ? "مناسبت‌ها و تعطیلات \(AppStrings.jalaliMonthName(displayMonth, lang: .fa))"
                                        : "\(AppStrings.jalaliMonthName(displayMonth, lang: .en)) Holidays & Occasions",
                                    systemImage: "calendar.badge.exclamationmark"
                                )
                                .font(.subheadline.weight(.black))
                                .foregroundStyle(.primary)

                                ForEach(monthHolidays) { h in
                                    HStack(spacing: 10) {
                                        Text(AppStrings.formatDigits(String(h.jalali.suffix(2)), lang: lang))
                                            .font(.caption.weight(.black))
                                            .foregroundStyle(.white)
                                            .frame(width: 28, height: 28)
                                            .background(CatCalPalette.holidayRed, in: Circle())

                                        Text(h.localizedName(lang: lang))
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(.primary)

                                        Spacer()

                                        Text(AppStrings.officialHoliday(lang))
                                            .font(.caption2.weight(.bold))
                                            .foregroundStyle(CatCalPalette.holidayRed)
                                    }
                                }

                                ForEach(monthCultural) { occ in
                                    HStack(spacing: 10) {
                                        Text(AppStrings.formatNumber(occ.day, lang: lang))
                                            .font(.caption.weight(.black))
                                            .foregroundStyle(.white)
                                            .frame(width: 28, height: 28)
                                            .background(Color.purple, in: Circle())

                                        Text(occ.localizedName(lang: lang))
                                            .font(.subheadline.weight(.medium))
                                            .foregroundStyle(.primary)

                                        Spacer()
                                    }
                                }
                            }
                            .liquidGlassCard(cornerRadius: 24, padding: 16)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
            .onAppear {
                bobbing = true
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        let now = Date()
                        let j = JalaliCalendarEngine.jalaliComponents(from: now)
                        #if canImport(UIKit)
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        #endif
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                            selectedDate = now
                            displayYear = j.year
                            displayMonth = j.month
                        }
                    } label: {
                        Text(AppStrings.today(lang))
                            .font(.subheadline.weight(.bold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .liquidGlassPill(tint: CatCalPalette.lime)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 8) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                settings.language = (settings.language == .fa) ? .en : .fa
                            }
                        } label: {
                            Text(settings.language == .fa ? "EN" : "فا")
                                .font(.caption.weight(.black))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .liquidGlassPill(tint: CatCalPalette.babyPink)
                        }

                        Button {
                            showSettings = true
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .font(.subheadline.weight(.bold))
                                .padding(7)
                                .liquidGlassPill()
                        }
                    }
                }
            }
            .sheet(isPresented: $showAddEvent) {
                AddEventSheet(initialDate: selectedDate)
            }
            .sheet(isPresented: $showSettings) {
                SettingsScreen()
            }
            .sheet(isPresented: $showMonthPicker) {
                MonthYearJumpSheet(
                    year: $displayYear,
                    month: $displayMonth,
                    lang: lang
                )
                .presentationDetents([.height(340)])
            }
        }
    }

    private func changeMonth(by delta: Int) {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
        let shifted = JalaliCalendarEngine.shiftMonth(year: displayYear, month: displayMonth, delta: delta)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
            displayYear = shifted.year
            displayMonth = shifted.month
        }
    }

    private func eventRow(icon: String, tint: Color, title: String, badge: String?) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(tint)
                .frame(width: 30, height: 30)
                .background(tint.opacity(0.14), in: Circle())

            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)

            Spacer()

            if let badge {
                Text(badge)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(tint)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(tint.opacity(0.12), in: Capsule())
            }
        }
        .padding(.vertical, 2)
    }
}

private struct MonthYearJumpSheet: View {
    @Binding var year: Int
    @Binding var month: Int
    let lang: AppLanguage
    @Environment(\.dismiss) private var dismiss

    private let years = Array(1404...1410)
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 3)

    var body: some View {
        NavigationStack {
            ZStack {
                PastelGlassBackground()
                VStack(spacing: 14) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(years, id: \.self) { y in
                                Button {
                                    year = y
                                } label: {
                                    Text(AppStrings.formatNumber(y, lang: lang))
                                        .font(.subheadline.weight(.black))
                                        .foregroundStyle(year == y ? .white : .primary)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(
                                            year == y ? CatCalPalette.accentBlue : Color.primary.opacity(0.06),
                                            in: Capsule()
                                        )
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }

                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(1...12, id: \.self) { m in
                            Button {
                                month = m
                                dismiss()
                            } label: {
                                Text(AppStrings.jalaliMonthName(m, lang: lang))
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(month == m ? .white : .primary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(
                                        month == m ? CatCalPalette.accentBlue : Color.white.opacity(0.55),
                                        in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    )
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .navigationTitle(lang == .fa ? "پرش به ماه و سال" : "Jump to Month & Year")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(lang == .fa ? "تأیید" : "Done") { dismiss() }
                }
            }
        }
    }
}
