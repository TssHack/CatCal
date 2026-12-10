import Foundation

// MARK: - iyazdanicharati/IranHollidaysJSON Schema (1404..1410)

struct UpstreamYearHolidayFile: Codable {
    let data: [UpstreamHolidayEntry]
    let totalCount: Int?
}

struct UpstreamHolidayEntry: Codable {
    let date: String
    let shamsiDate: String
    let isHoliday: Bool
    let holidayDesription: String? // Exact key spelling in upstream JSON
}

// MARK: - Supplemental English Names Schema (1404..1405)

struct IranHolidayFile: Codable {
    let schemaVersion: Int
    let needsReview: Bool?
    let generatedAt: String?
    let holidays: [IranHoliday]
}

struct IranHoliday: Codable, Identifiable, Hashable {
    let date: String      // ISO YYYY-MM-DD (Gregorian)
    let jalali: String    // YYYY/MM/DD (Jalali)
    let nameFa: String
    let nameEn: String
    let kind: String      // "solar" | "lunar" | "upstream"

    var id: String { "\(jalali)-\(nameFa)" }

    func localizedName(lang: AppLanguage) -> String {
        if lang == .fa {
            return nameFa
        }
        return nameEn.isEmpty ? nameFa : nameEn
    }
}

struct CulturalOccasion: Identifiable, Hashable {
    let month: Int
    let day: Int
    let nameFa: String
    let nameEn: String

    var id: String { "\(month)-\(day)-\(nameEn)" }

    func localizedName(lang: AppLanguage) -> String {
        lang == .fa ? nameFa : nameEn
    }

    static let persianCulturalDefaults: [CulturalOccasion] = [
        CulturalOccasion(month: 1, day: 6, nameFa: "زادروز زرتشت", nameEn: "Birth of Zoroaster"),
        CulturalOccasion(month: 2, day: 3, nameFa: "اردیبهشتگان", nameEn: "Ordibeheshtegan"),
        CulturalOccasion(month: 3, day: 6, nameFa: "خردادگان", nameEn: "Khordadegan"),
        CulturalOccasion(month: 4, day: 13, nameFa: "جشن تیرگان", nameEn: "Tirgan Festival"),
        CulturalOccasion(month: 5, day: 7, nameFa: "امردادگان", nameEn: "Amordadegan"),
        CulturalOccasion(month: 6, day: 4, nameFa: "شهریورگان", nameEn: "Shahrivaregan"),
        CulturalOccasion(month: 7, day: 16, nameFa: "جشن مهرگان", nameEn: "Mehregan Festival"),
        CulturalOccasion(month: 8, day: 10, nameFa: "آبانگان", nameEn: "Abanegan"),
        CulturalOccasion(month: 9, day: 9, nameFa: "آذرگان", nameEn: "Azaregan"),
        CulturalOccasion(month: 9, day: 30, nameFa: "شب یلدا (چله)", nameEn: "Yalda Night"),
        CulturalOccasion(month: 11, day: 10, nameFa: "جشن سده", nameEn: "Sadeh Festival"),
        CulturalOccasion(month: 11, day: 29, nameFa: "جشن سپندارمذگان (روز عشق ایرانی)", nameEn: "Sepandarmazgan (Persian Love Day)")
    ]
}
