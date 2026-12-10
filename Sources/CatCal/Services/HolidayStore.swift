import Foundation

@MainActor
final class HolidayStore: ObservableObject {
    @Published private(set) var holidaysByIsoDate: [String: [IranHoliday]] = [:]
    @Published private(set) var allHolidays: [IranHoliday] = []

    init() {
        loadBundledHolidays()
    }

    private func loadBundledHolidays() {
        guard let url = Bundle.catCalResources.url(forResource: "iran_holidays", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode(IranHolidayFile.self, from: data) else {
            return
        }
        allHolidays = decoded.holidays
        holidaysByIsoDate = Dictionary(grouping: decoded.holidays, by: \.date)
    }

    func holidays(on date: Date) -> [IranHoliday] {
        let key = JalaliCalendarEngine.isoKey(for: date)
        return holidaysByIsoDate[key] ?? []
    }

    func isOfficialHoliday(_ date: Date) -> Bool {
        !holidays(on: date).isEmpty
    }

    func culturalOccasions(on date: Date) -> [CulturalOccasion] {
        let j = JalaliCalendarEngine.jalaliComponents(from: date)
        return CulturalOccasion.persianCulturalDefaults.filter { $0.month == j.month && $0.day == j.day }
    }
}
