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
    let date: String      // ISO YYYY-MM-DD or YYYY/MM/DD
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
    let isGregorian: Bool

    init(month: Int, day: Int, nameFa: String, nameEn: String, isGregorian: Bool = false) {
        self.month = month
        self.day = day
        self.nameFa = nameFa
        self.nameEn = nameEn
        self.isGregorian = isGregorian
    }

    var id: String { "\(isGregorian ? "g" : "j")-\(month)-\(day)-\(nameEn)" }

    func localizedName(lang: AppLanguage) -> String {
        lang == .fa ? nameFa : nameEn
    }

    /// Rich collection of Iranian cultural, historical, literary & international occasions
    static let persianCulturalDefaults: [CulturalOccasion] = [
        // Farvardin (1)
        CulturalOccasion(month: 1, day: 1, nameFa: "آغاز بهار و سال نو شمسی", nameEn: "Start of Spring & Persian New Year"),
        CulturalOccasion(month: 1, day: 6, nameFa: "زادروز زرتشت / روز امید", nameEn: "Birth of Zoroaster / Day of Hope"),
        CulturalOccasion(month: 1, day: 10, nameFa: "جشن آبانگاه", nameEn: "Abangah Festival"),
        CulturalOccasion(month: 1, day: 13, nameFa: "جشن سیزده‌به‌در (روز طبیعت)", nameEn: "Sizdah Bedar (Nature Day)"),
        CulturalOccasion(month: 1, day: 19, nameFa: "فروردینگان", nameEn: "Farvardinegan"),
        CulturalOccasion(month: 1, day: 25, nameFa: "روز بزرگداشت عطار نیشابوری", nameEn: "Attar of Nishapur Day"),
        // Ordibehesht (2)
        CulturalOccasion(month: 2, day: 1, nameFa: "روز بزرگداشت سعدی", nameEn: "Saadi Commemoration Day"),
        CulturalOccasion(month: 2, day: 2, nameFa: "روز زمین پاک", nameEn: "Earth Day"),
        CulturalOccasion(month: 2, day: 3, nameFa: "جشن اردیبهشتگان / روز شیخ بهایی", nameEn: "Ordibeheshtegan / Sheikh Bahai Day"),
        CulturalOccasion(month: 2, day: 10, nameFa: "روز ملی خلیج فارس", nameEn: "National Persian Gulf Day"),
        CulturalOccasion(month: 2, day: 12, nameFa: "روز معلم", nameEn: "Teachers' Day"),
        CulturalOccasion(month: 2, day: 15, nameFa: "روز شیراز", nameEn: "Shiraz Day"),
        CulturalOccasion(month: 2, day: 25, nameFa: "روز بزرگداشت فردوسی و پاسداشت زبان فارسی", nameEn: "Ferdowsi & Persian Language Day"),
        CulturalOccasion(month: 2, day: 28, nameFa: "روز بزرگداشت حکیم عمر خیام", nameEn: "Omar Khayyam Day"),
        // Khordad (3)
        CulturalOccasion(month: 3, day: 1, nameFa: "روز بزرگداشت ملاصدرا", nameEn: "Mulla Sadra Day"),
        CulturalOccasion(month: 3, day: 6, nameFa: "جشن خردادگان", nameEn: "Khordadegan Festival"),
        CulturalOccasion(month: 3, day: 15, nameFa: "روز جهانی محیط زیست", nameEn: "World Environment Day"),
        CulturalOccasion(month: 3, day: 20, nameFa: "روز جهانی صنایع دستی", nameEn: "World Handicrafts Day"),
        // Tir (4)
        CulturalOccasion(month: 4, day: 1, nameFa: "آغاز تابستان / جشن آب‌پاشان", nameEn: "Start of Summer"),
        CulturalOccasion(month: 4, day: 10, nameFa: "روز صنعت و معدن", nameEn: "Industry & Mine Day"),
        CulturalOccasion(month: 4, day: 13, nameFa: "جشن تیرگان", nameEn: "Tirgan Festival"),
        CulturalOccasion(month: 4, day: 14, nameFa: "روز قلم", nameEn: "Pen & Writers Day"),
        // Mordad (5)
        CulturalOccasion(month: 5, day: 7, nameFa: "جشن امردادگان", nameEn: "Amordadegan Festival"),
        CulturalOccasion(month: 5, day: 14, nameFa: "سالروز صدور فرمان مشروطیت", nameEn: "Constitutional Revolution Day"),
        CulturalOccasion(month: 5, day: 17, nameFa: "روز خبرنگار", nameEn: "Journalists' Day"),
        CulturalOccasion(month: 5, day: 22, nameFa: "روز جهانی چپ‌دست‌ها", nameEn: "International Left-Handers Day"),
        CulturalOccasion(month: 5, day: 28, nameFa: "روز جهانی عکاسی", nameEn: "World Photography Day"),
        // Shahrivar (6)
        CulturalOccasion(month: 6, day: 1, nameFa: "روز پزشک (زادروز ابن‌سینا)", nameEn: "Doctors' Day (Avicenna)"),
        CulturalOccasion(month: 6, day: 4, nameFa: "جشن شهریورگان", nameEn: "Shahrivaregan Festival"),
        CulturalOccasion(month: 6, day: 5, nameFa: "روز داروساز (بزرگداشت زکریای رازی)", nameEn: "Pharmacists' Day (Razi)"),
        CulturalOccasion(month: 6, day: 13, nameFa: "روز بزرگداشت ابوریحان بیرونی", nameEn: "Al-Biruni Day"),
        CulturalOccasion(month: 6, day: 21, nameFa: "روز ملی سینما", nameEn: "National Cinema Day"),
        CulturalOccasion(month: 6, day: 22, nameFa: "روز برنامه‌نویس 💻", nameEn: "Programmers' Day 💻"),
        CulturalOccasion(month: 6, day: 27, nameFa: "روز شعر و ادب فارسی (بزرگداشت استاد شهریار)", nameEn: "Persian Poetry & Shahriar Day"),
        // Mehr (7)
        CulturalOccasion(month: 7, day: 1, nameFa: "آغاز پاییز 🍁", nameEn: "Start of Autumn 🍁"),
        CulturalOccasion(month: 7, day: 7, nameFa: "روز آتش‌نشانی و ایمنی", nameEn: "Firefighters' Day"),
        CulturalOccasion(month: 7, day: 8, nameFa: "روز بزرگداشت مولانا", nameEn: "Rumi Commemoration Day"),
        CulturalOccasion(month: 7, day: 13, nameFa: "روز جهانی معلم", nameEn: "World Teachers' Day"),
        CulturalOccasion(month: 7, day: 16, nameFa: "جشن مهرگان", nameEn: "Mehregan Festival"),
        CulturalOccasion(month: 7, day: 20, nameFa: "روز بزرگداشت حافظ شیرازی", nameEn: "Hafez Commemoration Day"),
        CulturalOccasion(month: 7, day: 26, nameFa: "روز تربیت بدنی و ورزش", nameEn: "Sports & Fitness Day"),
        // Aban (8)
        CulturalOccasion(month: 8, day: 7, nameFa: "روز بزرگداشت کوروش بزرگ", nameEn: "Cyrus the Great Day"),
        CulturalOccasion(month: 8, day: 10, nameFa: "جشن آبانگان", nameEn: "Abanegan Festival"),
        CulturalOccasion(month: 8, day: 24, nameFa: "روز کتاب و کتابخوانی", nameEn: "Book & Reading Day"),
        // Azar (9)
        CulturalOccasion(month: 9, day: 1, nameFa: "آذر جشن", nameEn: "Azar Festival"),
        CulturalOccasion(month: 9, day: 9, nameFa: "جشن آذرگان", nameEn: "Azaregan Festival"),
        CulturalOccasion(month: 9, day: 16, nameFa: "روز دانشجو 🎓", nameEn: "Students' Day 🎓"),
        CulturalOccasion(month: 9, day: 25, nameFa: "روز پژوهش", nameEn: "Research Day"),
        CulturalOccasion(month: 9, day: 30, nameFa: "شب یلدا (جشن چله) 🍉", nameEn: "Yalda Night (Winter Solstice) 🍉"),
        // Dey (10)
        CulturalOccasion(month: 10, day: 1, nameFa: "آغاز زمستان / جشن دیگان ❄️", nameEn: "Start of Winter / Deygan ❄️"),
        CulturalOccasion(month: 10, day: 5, nameFa: "جشن کریسمس / دی‌به‌آذر", nameEn: "Dey-be-Azar"),
        CulturalOccasion(month: 10, day: 8, nameFa: "دی‌به‌مهر", nameEn: "Dey-be-Mehr"),
        CulturalOccasion(month: 10, day: 15, nameFa: "جشن بتیکان / دی‌به‌دین", nameEn: "Dey-be-Din"),
        // Bahman (11)
        CulturalOccasion(month: 11, day: 2, nameFa: "جشن بهمنگان", nameEn: "Bahmanegan Festival"),
        CulturalOccasion(month: 11, day: 10, nameFa: "جشن سده 🔥", nameEn: "Sadeh Fire Festival 🔥"),
        CulturalOccasion(month: 11, day: 29, nameFa: "جشن سپندارمذگان (روز عشق ایرانی) 💖", nameEn: "Sepandarmazgan (Persian Love Day) 💖"),
        // Esfand (12)
        CulturalOccasion(month: 12, day: 5, nameFa: "روز مهندس (بزرگداشت خواجه نصیرالدین طوسی)", nameEn: "Engineers' Day (Nasir al-Din al-Tusi)"),
        CulturalOccasion(month: 12, day: 15, nameFa: "روز درختکاری 🌱", nameEn: "Tree Planting Day 🌱"),
        CulturalOccasion(month: 12, day: 29, nameFa: "روز ملی شدن صنعت نفت ایران", nameEn: "Oil Nationalization Day"),
        // Key International Gregorian Occasions
        CulturalOccasion(month: 1, day: 1, nameFa: "آغاز سال نو میلادی 🎆", nameEn: "New Year's Day 🎆", isGregorian: true),
        CulturalOccasion(month: 2, day: 14, nameFa: "روز ولنتاین 💝", nameEn: "Valentine's Day 💝", isGregorian: true),
        CulturalOccasion(month: 3, day: 8, nameFa: "روز جهانی زن 💐", nameEn: "International Women's Day 💐", isGregorian: true),
        CulturalOccasion(month: 10, day: 31, nameFa: "هالووین 🎃", nameEn: "Halloween 🎃", isGregorian: true),
        CulturalOccasion(month: 12, day: 25, nameFa: "جشن کریسمس 🎄", nameEn: "Christmas Day 🎄", isGregorian: true)
    ]
}
