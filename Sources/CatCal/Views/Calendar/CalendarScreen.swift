import SwiftUI

struct CalendarScreen: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var holidayStore: HolidayStore
    @EnvironmentObject private var eventStore: EventStore

    @State private var selectedDate: Date = Date()
    @State private var displayYear: Int = JalaliCalendarEngine.jalaliComponents(from: Date()).year
    @State private var displayMonth: Int = JalaliCalendarEngine.jalaliComponents(from: Date()).month
    @State private var showAddEvent = false
    @State private var catMoodIndex = 0

    private let moods: [CatBlobExpression] = [.happy, .excited, .wink, .neutral]

    var body: some View {
        let lang = settings.language
        let holidays = holidayStore.holidays(on: selectedDate)
        let cultural = holidayStore.culturalOccasions(on: selectedDate)
        let personalEvents = eventStore.events(on: selectedDate)
        let isFriday = JalaliCalendarEngine.isFriday(selectedDate)
        let hasBirthdayToday = personalEvents.contains { $0.kind == .birthday }

        NavigationStack {
            ZStack {
                PastelGlassBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // 1. Liquid Glass Hero Card with Interactive CatBlob Mascot
                        HStack(spacing: 14) {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 6) {
                                    Text("CatCal")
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
                                            .background(CatCalPalette.holidayRed.opacity(0.12), in: Capsule())
                                    }
                                }

                                Text(JalaliCalendarEngine.formattedJalaliFull(selectedDate, lang: lang))
                                    .font(.title2.weight(.black))
                                    .foregroundStyle(.primary)

                                HStack(spacing: 10) {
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
                                }
                            )
                            .frame(width: 82, height: 82)
                        }
                        .liquidGlassCard(tint: settings.mascotColor.color, cornerRadius: 26, padding: 16)

                        // 2. Liquid Glass Calendar Card
                        VStack(spacing: 14) {
                            // Month Navigation Header
                            HStack {
                                Button {
                                    let prev = JalaliCalendarEngine.shiftMonth(year: displayYear, month: displayMonth, delta: -1)
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        displayYear = prev.year
                                        displayMonth = prev.month
                                    }
                                } label: {
                                    Image(systemName: lang == .fa ? "chevron.right" : "chevron.left")
                                        .font(.body.weight(.bold))
                                        .frame(width: 36, height: 36)
                                        .liquidGlassPill()
                                }

                                Spacer()

                                VStack(spacing: 1) {
                                    Text("\(AppStrings.jalaliMonthName(displayMonth, lang: lang)) \(AppStrings.formatNumber(displayYear, lang: lang))")
                                        .font(.headline.weight(.black))
                                }

                                Spacer()

                                Button {
                                    let next = JalaliCalendarEngine.shiftMonth(year: displayYear, month: displayMonth, delta: 1)
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        displayYear = next.year
                                        displayMonth = next.month
                                    }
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
                        }
                        .liquidGlassCard(cornerRadius: 26, padding: 16)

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
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        let now = Date()
                        let j = JalaliCalendarEngine.jalaliComponents(from: now)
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
                }
            }
            .sheet(isPresented: $showAddEvent) {
                AddEventSheet(initialDate: selectedDate)
            }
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
