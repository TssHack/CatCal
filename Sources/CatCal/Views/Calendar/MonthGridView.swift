import SwiftUI

struct MonthGridView: View {
    let year: Int
    let month: Int
    @Binding var selectedDate: Date
    let lang: AppLanguage

    @EnvironmentObject private var holidayStore: HolidayStore
    @EnvironmentObject private var eventStore: EventStore

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    var body: some View {
        let cells = JalaliCalendarEngine.monthCells(year: year, month: month)
        let weekdays = AppStrings.shortWeekdays(lang: lang)

        VStack(spacing: 10) {
            // Weekday headers
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(Array(weekdays.enumerated()), id: \.offset) { idx, dayName in
                    Text(dayName)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(idx == 6 ? CatCalPalette.holidayRed : .secondary)
                        .frame(maxWidth: .infinity)
                }
            }

            // Day cells
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(cells) { cell in
                    if let date = cell.date, let jDay = cell.jalaliDay, let gDay = cell.gregorianDay {
                        let isSelected = JalaliCalendarEngine.isSameDay(date, selectedDate)
                        let isHoliday = cell.isFriday || holidayStore.isOfficialHoliday(date)
                        let hasCultural = !holidayStore.culturalOccasions(on: date).isEmpty
                        let dayEvents = eventStore.events(on: date)
                        let hasBirthday = dayEvents.contains { $0.kind == .birthday }

                        Button {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
                                selectedDate = date
                            }
                        } label: {
                            VStack(spacing: 2) {
                                Text(AppStrings.formatNumber(jDay, lang: lang))
                                    .font(.system(size: 16, weight: isSelected || cell.isToday ? .heavy : .semibold, design: .rounded))
                                    .foregroundStyle(
                                        isSelected ? Color.white :
                                            (isHoliday ? CatCalPalette.holidayRed : Color.primary)
                                    )

                                Text("\(gDay)")
                                    .font(.system(size: 9, weight: .medium, design: .rounded))
                                    .foregroundStyle(isSelected ? Color.white.opacity(0.85) : Color.secondary.opacity(0.75))

                                // Indicator dots
                                HStack(spacing: 3) {
                                    if holidayStore.isOfficialHoliday(date) {
                                        Circle()
                                            .fill(isSelected ? Color.white : CatCalPalette.holidayRed)
                                            .frame(width: 4.5, height: 4.5)
                                    }
                                    if hasBirthday {
                                        Circle()
                                            .fill(isSelected ? Color.yellow : Color.pink)
                                            .frame(width: 4.5, height: 4.5)
                                    } else if !dayEvents.isEmpty {
                                        Circle()
                                            .fill(isSelected ? Color.white : CatCalPalette.accentBlue)
                                            .frame(width: 4.5, height: 4.5)
                                    } else if hasCultural {
                                        Circle()
                                            .fill(isSelected ? Color.white : Color.purple)
                                            .frame(width: 4.5, height: 4.5)
                                    }
                                }
                                .frame(height: 5)
                            }
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background {
                                if isSelected {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    isHoliday ? CatCalPalette.holidayRed : CatCalPalette.accentBlue,
                                                    isHoliday ? Color.pink : Color.indigo
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                } else if cell.isToday {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(CatCalPalette.skyBlue.opacity(0.32))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .strokeBorder(CatCalPalette.accentBlue.opacity(0.65), lineWidth: 1.5)
                                        )
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    } else {
                        Color.clear
                            .frame(height: 48)
                    }
                }
            }
        }
    }
}
