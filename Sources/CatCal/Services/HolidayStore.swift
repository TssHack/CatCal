import Foundation

@MainActor
final class HolidayStore: ObservableObject {
    @Published private(set) var holidaysByJalaliKey: [String: [IranHoliday]] = [:]
    @Published private(set) var allHolidays: [IranHoliday] = []

    init() {
        loadAllHolidays()
    }

    private func resourceURL(name: String, ext: String) -> URL? {
        Bundle.catCalResources.url(forResource: name, withExtension: ext)
            ?? Bundle.catCalResources.url(forResource: name, withExtension: ext, subdirectory: "Resources")
    }

    private func loadAllHolidays() {
        // 1. Load optional English translations map from iran_holidays.json (keyed by YYYY/MM/DD)
        var englishNameByJalali: [String: String] = [:]
        if let enUrl = resourceURL(name: "iran_holidays", ext: "json"),
           let enData = try? Data(contentsOf: enUrl),
           let enDecoded = try? JSONDecoder().decode(IranHolidayFile.self, from: enData) {
            for h in enDecoded.holidays {
                englishNameByJalali[h.jalali] = h.nameEn
            }
        }

        // 2. Load 7 full years (1404..1410) from iyazdanicharati/IranHollidaysJSON
        var collected: [IranHoliday] = []
        let years = 1404...1410

        for year in years {
            guard let url = resourceURL(name: "holidays_\(year)", ext: "json"),
                  let data = try? Data(contentsOf: url),
                  let decoded = try? JSONDecoder().decode(UpstreamYearHolidayFile.self, from: data) else {
                continue
            }

            for entry in decoded.data {
                let rawDesc = entry.holidayDesription?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                guard entry.isHoliday || !rawDesc.isEmpty else { continue }
                let cleanFa = rawDesc.isEmpty ? "تعطیل رسمی" : rawDesc
                let key = normalizeJalaliKey(entry.shamsiDate)
                let enName = englishNameByJalali[key] ?? Self.guessEnglishTitle(fromFa: cleanFa)

                collected.append(
                    IranHoliday(
                        date: key,
                        jalali: key,
                        nameFa: cleanFa,
                        nameEn: enName,
                        kind: "upstream"
                    )
                )
            }
        }

        allHolidays = collected
        holidaysByJalaliKey = Dictionary(grouping: collected, by: \.jalali)
    }

    /// Normalizes any Persian/Arabic numerals in YYYY/MM/DD keys into ASCII YYYY/MM/DD
    private func normalizeJalaliKey(_ raw: String) -> String {
        let persian = Array("۰۱۲۳۴۵۶۷۸۹")
        let arabic  = Array("٠١٢٣٤٥٦٧٨٩")
        var out = ""
        for ch in raw {
            if let idx = persian.firstIndex(of: ch) {
                out.append(String(idx))
            } else if let idx = arabic.firstIndex(of: ch) {
                out.append(String(idx))
            } else {
                out.append(ch)
            }
        }
        return out
    }

    func jalaliKey(for date: Date) -> String {
        let j = JalaliCalendarEngine.jalaliComponents(from: date)
        return String(format: "%04d/%02d/%02d", j.year, j.month, j.day)
    }

    func holidays(on date: Date) -> [IranHoliday] {
        holidaysByJalaliKey[jalaliKey(for: date)] ?? []
    }

    func isOfficialHoliday(_ date: Date) -> Bool {
        !holidays(on: date).isEmpty
    }

    func culturalOccasions(on date: Date) -> [CulturalOccasion] {
        let j = JalaliCalendarEngine.jalaliComponents(from: date)
        let g = JalaliCalendarEngine.gregorianCalendar.dateComponents([.month, .day], from: date)
        let gMonth = g.month ?? 1
        let gDay = g.day ?? 1

        return CulturalOccasion.persianCulturalDefaults.filter { occ in
            if occ.isGregorian {
                return occ.month == gMonth && occ.day == gDay
            } else {
                return occ.month == j.month && occ.day == j.day
            }
        }
    }

    func searchHolidays(query: String, limit: Int = 20) -> [IranHoliday] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return Array(allHolidays.prefix(limit)) }
        return Array(
            allHolidays.filter {
                $0.nameFa.lowercased().contains(q)
                    || $0.nameEn.lowercased().contains(q)
                    || $0.jalali.contains(q)
            }.prefix(limit)
        )
    }

    private static func guessEnglishTitle(fromFa fa: String) -> String {
        if fa.contains("نوروز") { return "Nowruz Holiday" }
        if fa.contains("سیزده") || fa.contains("طبیعت") { return "Nature Day (Sizdah Bedar)" }
        if fa.contains("جمهوری اسلامی") { return "Islamic Republic Day" }
        if fa.contains("انقلاب") { return "Revolution Day" }
        if fa.contains("نفت") { return "Oil Nationalization Day" }
        if fa.contains("فطر") { return "Eid al-Fitr" }
        if fa.contains("قربان") { return "Eid al-Adha" }
        if fa.contains("غدیر") { return "Eid al-Ghadir" }
        if fa.contains("تاسوعا") { return "Tasua" }
        if fa.contains("عاشورا") { return "Ashura" }
        if fa.contains("اربعین") { return "Arbaeen" }
        if fa.contains("مبعث") { return "Mab'ath" }
        if fa.contains("خرداد") { return "15 Khordad" }
        if fa.contains("خمینی") { return "Death of Imam Khomeini" }
        if fa.contains("رضا") { return "Martyrdom of Imam Reza" }
        if fa.contains("صادق") && fa.contains("شهادت") { return "Martyrdom of Imam Sadegh" }
        if fa.contains("علی") && fa.contains("شهادت") { return "Martyrdom of Imam Ali" }
        if fa.contains("علی") && fa.contains("ولادت") { return "Birth of Imam Ali" }
        if fa.contains("فاطمه") { return "Martyrdom of Fatemeh" }
        if fa.contains("زمان") || fa.contains("مهدی") { return "Birth of Imam Mahdi" }
        if fa.contains("پیامبر") && fa.contains("میلاد") { return "Birth of the Prophet" }
        if fa.contains("پیامبر") { return "Demise of the Prophet" }
        return "Public Holiday"
    }
}
