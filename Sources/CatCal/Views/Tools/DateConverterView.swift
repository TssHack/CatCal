import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct DateConverterView: View {
    @EnvironmentObject private var settings: AppSettings

    @State private var selectedDate: Date = Date()
    @State private var birthDate: Date = JalaliCalendarEngine.date(fromJalaliYear: 1378, month: 6, day: 15) ?? Date()
    @State private var mode: Int = 0 // 0 = Converter, 1 = Age Calculator

    var body: some View {
        let lang = settings.language

        ZStack {
            PastelGlassBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Header Mascot
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(lang == .fa ? "تبدیل تاریخ و محاسبه سن" : "Date Converter & Age")
                                .font(.title3.weight(.black))
                            Text(lang == .fa ? "تبدیل دقیق شمسی، میلادی و قمری" : "Exact Jalali, Gregorian & Hijri conversion")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        CatBlobView(
                            catColor: .lilac,
                            expression: .wink,
                            accessory: mode == 1 ? .partyHat : .purpleBow
                        )
                        .frame(width: 72, height: 72)
                    }
                    .liquidGlassCard(tint: CatCalPalette.lilac, cornerRadius: 24, padding: 16)

                    Picker("", selection: $mode) {
                        Text(lang == .fa ? "تبدیل تاریخ" : "Converter").tag(0)
                        Text(lang == .fa ? "محاسبه سن دقیق" : "Age Calculator").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .liquidGlassCard(cornerRadius: 18, padding: 10)

                    if mode == 0 {
                        converterCard(lang: lang)
                    } else {
                        ageCalculatorCard(lang: lang)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 98)
            }
        }
        .navigationTitle(lang == .fa ? "تبدیل تاریخ" : "Date Tools")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func converterCard(lang: AppLanguage) -> some View {
        VStack(spacing: 14) {
            DatePicker(
                lang == .fa ? "تاریخ مورد نظر (شمسی)" : "Pick Date (Jalali)",
                selection: $selectedDate,
                displayedComponents: .date
            )
            .environment(\.calendar, JalaliCalendarEngine.persianCalendar)
            .environment(\.locale, lang.locale)
            .liquidGlassCard(cornerRadius: 22, padding: 14)

            VStack(spacing: 12) {
                resultRow(
                    label: lang == .fa ? "تقویم شمسی (جلالی)" : "Persian (Jalali)",
                    value: JalaliCalendarEngine.formattedJalaliFull(selectedDate, lang: lang),
                    tint: CatCalPalette.skyBlue
                )
                resultRow(
                    label: lang == .fa ? "تقویم میلادی" : "Gregorian",
                    value: JalaliCalendarEngine.formattedGregorian(selectedDate, lang: lang),
                    tint: CatCalPalette.babyPink
                )
                resultRow(
                    label: lang == .fa ? "تقویم هجری قمری" : "Islamic (Hijri)",
                    value: JalaliCalendarEngine.formattedHijri(selectedDate, lang: lang),
                    tint: CatCalPalette.lime
                )
            }
            .liquidGlassCard(cornerRadius: 24, padding: 16)
        }
    }

    @ViewBuilder
    private func ageCalculatorCard(lang: AppLanguage) -> some View {
        let cal = JalaliCalendarEngine.persianCalendar
        let comps = cal.dateComponents([.year, .month, .day], from: birthDate, to: Date())
        let years = max(0, comps.year ?? 0)
        let months = max(0, comps.month ?? 0)
        let days = max(0, comps.day ?? 0)
        let totalDays = max(0, cal.dateComponents([.day], from: birthDate, to: Date()).day ?? 0)
        let untilNext = JalaliCalendarEngine.daysUntilNextBirthday(birthDate: birthDate)

        VStack(spacing: 14) {
            DatePicker(
                lang == .fa ? "تاریخ تولد (شمسی)" : "Birth Date (Jalali)",
                selection: $birthDate,
                in: ...Date(),
                displayedComponents: .date
            )
            .environment(\.calendar, JalaliCalendarEngine.persianCalendar)
            .environment(\.locale, lang.locale)
            .liquidGlassCard(cornerRadius: 22, padding: 14)

            VStack(spacing: 14) {
                HStack(spacing: 10) {
                    ageBox(value: years, label: lang == .fa ? "سال" : "Years", tint: CatCalPalette.skyBlue, lang: lang)
                    ageBox(value: months, label: lang == .fa ? "ماه" : "Months", tint: CatCalPalette.babyPink, lang: lang)
                    ageBox(value: days, label: lang == .fa ? "روز" : "Days", tint: CatCalPalette.lime, lang: lang)
                }

                Divider()

                HStack {
                    Text(lang == .fa ? "مجموع روزهای زندگی:" : "Total days lived:")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(AppStrings.formatNumber(totalDays, lang: lang)) \(lang == .fa ? "روز" : "days")")
                        .font(.subheadline.weight(.black))
                }

                HStack {
                    Text(lang == .fa ? "تا تولد بعدی:" : "Next birthday:")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(AppStrings.daysLeft(untilNext, lang: lang))
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(.pink)
                }
            }
            .liquidGlassCard(tint: CatCalPalette.babyPink, cornerRadius: 24, padding: 16)
        }
    }

    private func resultRow(label: String, value: String, tint: Color) -> some View {
        HStack {
            Text(label)
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.black))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(tint.opacity(0.45), in: Capsule())
        }
    }

    private func ageBox(value: Int, label: String, tint: Color, lang: AppLanguage) -> some View {
        VStack(spacing: 4) {
            Text(AppStrings.formatNumber(value, lang: lang))
                .font(.title2.weight(.black))
            Text(label)
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(tint.opacity(0.45), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
