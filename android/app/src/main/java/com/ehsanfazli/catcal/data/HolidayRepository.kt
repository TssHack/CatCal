package com.ehsanfazli.catcal.data

import android.content.Context
import com.ehsanfazli.catcal.core.JalaliCalendar
import com.ehsanfazli.catcal.core.JalaliDate
import org.json.JSONObject
import java.time.LocalDate

data class OfficialHoliday(
    val shamsiDate: String,
    val titleFa: String,
    val isHoliday: Boolean
)

data class CulturalOccasion(
    val month: Int,
    val day: Int,
    val titleFa: String,
    val titleEn: String,
    val emoji: String,
    val isGregorian: Boolean = false
)

class HolidayRepository(private val context: Context) {
    private val holidaysByKey = mutableMapOf<String, OfficialHoliday>()

    init {
        loadAllBundledYears()
    }

    private fun loadAllBundledYears() {
        val years = listOf(1404, 1405, 1406, 1407, 1408, 1409, 1410)
        for (year in years) {
            try {
                val text = context.assets.open("holidays_$year.json").bufferedReader().use { it.readText() }
                val root = JSONObject(text)
                val arr = root.optJSONArray("data") ?: continue
                for (i in 0 until arr.length()) {
                    val obj = arr.getJSONObject(i)
                    val isHol = obj.optBoolean("isHoliday", false)
                    val desc = obj.optString("holidayDesription", "").takeIf { it != "null" && it.isNotBlank() }
                        ?: obj.optString("holidayDescription", "").takeIf { it != "null" && it.isNotBlank() }
                    val rawShamsi = obj.optString("shamsiDate", "")
                    if (rawShamsi.isNotBlank() && (isHol || desc != null)) {
                        val normalized = normalizeShamsiKey(rawShamsi)
                        holidaysByKey[normalized] = OfficialHoliday(
                            shamsiDate = normalized,
                            titleFa = desc ?: "تعطیل رسمی",
                            isHoliday = isHol
                        )
                    }
                }
            } catch (_: Exception) {
                // Skip if missing
            }
        }
    }

    private fun normalizeShamsiKey(raw: String): String {
        val clean = JalaliCalendar.toEnglishDigits(raw.trim()).replace("-", "/")
        val parts = clean.split("/")
        if (parts.size == 3) {
            val y = parts[0].toIntOrNull() ?: return clean
            val m = parts[1].toIntOrNull() ?: return clean
            val d = parts[2].toIntOrNull() ?: return clean
            return String.format("%04d/%02d/%02d", y, m, d)
        }
        return clean
    }

    fun officialHoliday(j: JalaliDate): OfficialHoliday? = holidaysByKey[j.formattedKey()]

    fun isHoliday(j: JalaliDate, g: LocalDate): Boolean {
        if (JalaliCalendar.isFriday(g)) return true
        return holidaysByKey[j.formattedKey()]?.isHoliday == true
    }

    fun culturalOccasions(j: JalaliDate, g: LocalDate): List<CulturalOccasion> =
        persianCulturalDefaults.filter { occ ->
            if (occ.isGregorian) occ.month == g.monthValue && occ.day == g.dayOfMonth
            else occ.month == j.month && occ.day == j.day
        }

    fun occasionsForMonth(year: Int, month: Int): List<Pair<Int, String>> {
        val days = JalaliCalendar.daysInJalaliMonth(year, month)
        val result = mutableListOf<Pair<Int, String>>()
        for (d in 1..days) {
            val j = JalaliDate(year, month, d)
            val g = JalaliCalendar.jalaliToGregorian(j)
            val official = officialHoliday(j)
            if (official != null) {
                result.add(d to "🔴 ${official.titleFa}")
            }
            for (c in culturalOccasions(j, g)) {
                result.add(d to "${c.emoji} ${c.titleFa}")
            }
        }
        return result
    }

    companion object {
        val persianCulturalDefaults: List<CulturalOccasion> = listOf(
            // Farvardin
            CulturalOccasion(1, 1, "جشن نوروز و آغاز سال نو", "Nowruz — Persian New Year", "🌸"),
            CulturalOccasion(1, 6, "روز امید، روز شادباش‌نویسی و زادروز زرتشت", "Zoroaster's Birthday", "🔥"),
            CulturalOccasion(1, 10, "جشن آبان‌گاه", "Abangah Festival", "💧"),
            CulturalOccasion(1, 12, "روز جمهوری اسلامی ایران", "Islamic Republic Day", "🇮🇷"),
            CulturalOccasion(1, 13, "جشن سیزده‌بدر (روز طبیعت)", "Sizdah Bedar — Nature Day", "🌿"),
            CulturalOccasion(1, 19, "فروردینگان (جشن فروردین)", "Farvardinegan", "✨"),
            CulturalOccasion(1, 25, "روز بزرگداشت عطار نیشابوری", "Attar of Nishapur Day", "📜"),
            // Ordibehesht
            CulturalOccasion(2, 1, "روز بزرگداشت سعدی", "Saadi Commemoration Day", "📖"),
            CulturalOccasion(2, 3, "روز بزرگداشت شیخ بهایی و روز معمار", "Architects Day", "🏛️"),
            CulturalOccasion(2, 10, "روز ملی خلیج فارس", "National Persian Gulf Day", "🌊"),
            CulturalOccasion(2, 12, "روز معلم", "Teachers' Day", "🎓"),
            CulturalOccasion(2, 15, "جشن میانه بهار (اردیبهشتگان)", "Ordibeheshtegan", "🌷"),
            CulturalOccasion(2, 25, "روز پاسداشت زبان فارسی و بزرگداشت فردوسی", "Ferdowsi & Persian Language Day", "🦁"),
            CulturalOccasion(2, 28, "روز بزرگداشت حکیم عمر خیام", "Omar Khayyam Day", "🌟"),
            // Khordad
            CulturalOccasion(3, 1, "روز بهره‌وری و بزرگداشت ملاصدرا", "Mulla Sadra Day", "📚"),
            CulturalOccasion(3, 6, "خردادگان (جشن آب و آبادانی)", "Khordadegan", "💦"),
            CulturalOccasion(3, 14, "رحلت امام خمینی (ره)", "Imam Khomeini Demise", "🕯️"),
            CulturalOccasion(3, 15, "قیام ۱۵ خرداد", "15 Khordad Uprising", "🕊️"),
            // Tir
            CulturalOccasion(4, 1, "جشن آب‌پاشونک و آغاز تابستان", "Summer Solstice", "☀️"),
            CulturalOccasion(4, 10, "جشن تیرگان (روز بزرگداشت آرش کمانگیر)", "Tirgan Festival", "🏹"),
            CulturalOccasion(4, 14, "روز قلم", "Pen Day", "✒️"),
            // Mordad
            CulturalOccasion(5, 7, "امردادگان (جشن جاودانگی و سرسبزی)", "Amordadegan", "🌻"),
            CulturalOccasion(5, 14, "سالروز صدور فرمان مشروطیت", "Constitutional Revolution Day", "⚖️"),
            CulturalOccasion(5, 17, "روز خبرنگار", "Journalists' Day", "📰"),
            CulturalOccasion(5, 28, "سالروز کودتای ۲۸ مرداد", "28 Mordad Anniversary", "📜"),
            // Shahrivar
            CulturalOccasion(6, 1, "روز بزرگداشت ابوعلی سینا و روز پزشک", "Avicenna & Doctors' Day", "🩺"),
            CulturalOccasion(6, 4, "شهریورگان و روز کارمند", "Shahrivaregan", "⭐"),
            CulturalOccasion(6, 5, "روز بزرگداشت زکریای رازی و روز داروساز", "Razi & Pharmacists' Day", "⚗️"),
            CulturalOccasion(6, 13, "روز بزرگداشت ابوریحان بیرونی", "Al-Biruni Day", "🔭"),
            CulturalOccasion(6, 21, "روز سینما", "Cinema Day", "🎬"),
            CulturalOccasion(6, 27, "روز شعر و ادب فارسی و بزرگداشت استاد شهریار", "Master Shahriar & Persian Poetry Day", "🎻"),
            // Mehr
            CulturalOccasion(7, 1, "آغاز پاییز و بازگشایی مدارس", "Start of Autumn", "🍁"),
            CulturalOccasion(7, 8, "روز بزرگداشت مولانا جلال‌الدین بلخی", "Rumi Day", "🌀"),
            CulturalOccasion(7, 16, "جشن مهرگان (جشن دوستی و مهر)", "Mehregan Festival", "🍂"),
            CulturalOccasion(7, 20, "روز بزرگداشت حافظ شیرازی", "Hafez Commemoration Day", "🌹"),
            CulturalOccasion(7, 26, "روز تربیت بدنی و ورزش", "Sports Day", "⚽"),
            // Aban
            CulturalOccasion(8, 7, "روز بزرگداشت کوروش بزرگ", "Cyrus the Great Day", "👑"),
            CulturalOccasion(8, 10, "جشن آبانگان", "Abanegan Festival", "💧"),
            CulturalOccasion(8, 13, "روز دانش‌آموز", "Students' Day", "🎒"),
            CulturalOccasion(8, 24, "روز کتاب، کتاب‌خوانی و کتابدار", "Book & Reading Day", "📚"),
            // Azar
            CulturalOccasion(9, 1, "آذر جشن", "Azar Jashn", "🔥"),
            CulturalOccasion(9, 9, "جشن آذرگان", "Azaregan Festival", "🕯️"),
            CulturalOccasion(9, 16, "روز دانشجو", "University Students' Day", "🎓"),
            CulturalOccasion(9, 25, "روز پژوهش", "Research Day", "🔬"),
            CulturalOccasion(9, 30, "جشن شب یلدا (چله)", "Yalda Night", "🍉"),
            // Dey
            CulturalOccasion(10, 1, "روز میلاد خورشید و جشن خرم‌روز", "Khorram-Ruz / Winter Solstice", "❄️"),
            CulturalOccasion(10, 5, "روز ایمنی در برابر زلزله", "Earthquake Safety Day", "🛡️"),
            CulturalOccasion(10, 15, "دیگان", "Deygan Festival", "⛄"),
            // Bahman
            CulturalOccasion(11, 2, "بهمنگان", "Bahmanegan", "🕊️"),
            CulturalOccasion(11, 10, "جشن سده (جشن آتش و روشنایی)", "Sadeh Festival", "🔥"),
            CulturalOccasion(11, 12, "آغاز دهه فجر", "Fajr Decade", "🇮🇷"),
            CulturalOccasion(11, 22, "پیروزی انقلاب اسلامی ایران", "Revolution Day", "🇮🇷"),
            CulturalOccasion(11, 29, "جشن سپندارمذگان (روز عشق ایرانی)", "Sepandarmazgan — Persian Day of Love", "💖"),
            // Esfand
            CulturalOccasion(12, 5, "روز بزرگداشت خواجه نصیرالدین طوسی و روز مهندس", "Engineers' Day (Nasir al-Din Tusi)", "📐"),
            CulturalOccasion(12, 15, "روز درختکاری", "Tree Planting Day", "🌳"),
            CulturalOccasion(12, 20, "روز راه‌آهن و راهیان نور", "Esfand 20", "🚆"),
            CulturalOccasion(12, 25, "روز بزرگداشت پروین اعتصامی", "Parvin E'tesami Day", "🕊️"),
            CulturalOccasion(12, 29, "روز ملی شدن صنعت نفت ایران", "Oil Industry Nationalization Day", "⛽"),
            // Gregorian International Occasions
            CulturalOccasion(1, 1, "آغاز سال نو میلادی", "New Year's Day", "🎆", isGregorian = true),
            CulturalOccasion(2, 14, "روز ولنتاین", "Valentine's Day", "❤️", isGregorian = true),
            CulturalOccasion(3, 8, "روز جهانی زن", "International Women's Day", "💐", isGregorian = true),
            CulturalOccasion(4, 22, "روز جهانی زمین", "Earth Day", "🌍", isGregorian = true),
            CulturalOccasion(5, 1, "روز جهانی کارگر", "International Workers' Day", "🛠️", isGregorian = true),
            CulturalOccasion(10, 31, "هالووین", "Halloween", "🎃", isGregorian = true),
            CulturalOccasion(12, 25, "جشن کریسمس", "Christmas Day", "🎄", isGregorian = true)
        )
    }
}
