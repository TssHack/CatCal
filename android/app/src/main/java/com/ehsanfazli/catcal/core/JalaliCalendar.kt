package com.ehsanfazli.catcal.core

import java.time.DayOfWeek
import java.time.LocalDate
import java.time.ZoneId
import java.time.temporal.ChronoUnit

data class JalaliDate(
    val year: Int,
    val month: Int, // 1..12
    val day: Int    // 1..31
) : Comparable<JalaliDate> {
    override fun compareTo(other: JalaliDate): Int {
        if (year != other.year) return year - other.year
        if (month != other.month) return month - other.month
        return day - other.day
    }

    fun formattedKey(): String =
        String.format("%04d/%02d/%02d", year, month, day)
}

enum class PersianSeason(val nameFa: String, val nameEn: String, val emoji: String) {
    SPRING("بهار", "Spring", "🌸"),
    SUMMER("تابستان", "Summer", "🍃"),
    AUTUMN("پاییز", "Autumn", "🍁"),
    WINTER("زمستان", "Winter", "❄️")
}

object JalaliCalendar {
    val tehranZone: ZoneId = ZoneId.of("Asia/Tehran")

    val monthNamesFa = listOf(
        "فروردین", "اردیبهشت", "خرداد", "تیر", "مرداد", "شهریور",
        "مهر", "آبان", "آذر", "دی", "بهمن", "اسفند"
    )

    val monthNamesEn = listOf(
        "Farvardin", "Ordibehesht", "Khordad", "Tir", "Mordad", "Shahrivar",
        "Mehr", "Aban", "Azar", "Dey", "Bahman", "Esfand"
    )

    val weekdayShortFa = listOf("ش", "ی", "د", "س", "چ", "پ", "ج")
    val weekdayShortEn = listOf("Sa", "Su", "Mo", "Tu", "We", "Th", "Fr")

    val weekdayFullFa = listOf(
        "شنبه", "یکشنبه", "دوشنبه", "سه‌شنبه", "چهارشنبه", "پنجشنبه", "جمعه"
    )

    val weekdayFullEn = listOf(
        "Saturday", "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday"
    )

    fun todayGregorian(): LocalDate = LocalDate.now(tehranZone)
    fun todayJalali(): JalaliDate = gregorianToJalali(todayGregorian())

    fun isJalaliLeapYear(jy: Int): Boolean {
        val breaks = intArrayOf(1, 5, 9, 13, 17, 22, 26, 30)
        val r = ((jy - 474) % 2820 + 2820) % 2820 + 474
        val mod33 = ((r + 38) * 682) % 2816
        if (mod33 < 682) return true
        // Fallback standard 33-year check
        val m = jy % 33
        return breaks.contains(m)
    }

    fun daysInJalaliMonth(jy: Int, jm: Int): Int = when (jm) {
        in 1..6 -> 31
        in 7..11 -> 30
        12 -> if (isJalaliLeapYear(jy)) 30 else 29
        else -> 30
    }

    /** Exact Kazimierz Borkowski algorithm: Gregorian -> Jalali */
    fun gregorianToJalali(date: LocalDate): JalaliDate {
        val gy = date.year
        val gm = date.monthValue
        val gd = date.dayOfMonth

        val gdm = intArrayOf(0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334)
        val gy2 = if (gm > 2) gy + 1 else gy
        var days = 355666 + (365 * gy) + ((gy2 + 3) / 4) - ((gy2 + 99) / 100) +
            ((gy2 + 399) / 400) + gd + gdm[gm - 1]
        var jy = -1595 + (33 * (days / 12053))
        days %= 12053
        jy += 4 * (days / 1461)
        days %= 1461
        if (days > 365) {
            jy += (days - 1) / 365
            days = (days - 1) % 365
        }
        val jm: Int
        val jd: Int
        if (days < 186) {
            jm = 1 + (days / 31)
            jd = 1 + (days % 31)
        } else {
            jm = 7 + ((days - 186) / 30)
            jd = 1 + ((days - 186) % 30)
        }
        return JalaliDate(jy, jm, jd)
    }

    /** Exact Kazimierz Borkowski algorithm: Jalali -> Gregorian */
    fun jalaliToGregorian(j: JalaliDate): LocalDate {
        val jy = j.year + 1595
        var days = -355668 + (365 * jy) + ((jy / 33) * 8) + (((jy % 33) + 3) / 4) + j.day +
            if (j.month < 7) (j.month - 1) * 31 else ((j.month - 7) * 30) + 186
        var gy = 400 * (days / 146097)
        days %= 146097
        if (days > 36524) {
            gy += 100 * (--days / 36524)
            days %= 36524
            if (days >= 365) days++
        }
        gy += 4 * (days / 1461)
        days %= 1461
        if (days > 365) {
            gy += (days - 1) / 365
            days = (days - 1) % 365
        }
        var gd = days + 1
        val isGLeap = (gy % 4 == 0 && gy % 100 != 0) || (gy % 400 == 0)
        val salA = intArrayOf(0, 31, if (isGLeap) 29 else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)
        var gm = 1
        while (gm <= 12 && gd > salA[gm]) {
            gd -= salA[gm]
            gm++
        }
        return LocalDate.of(gy, gm, gd)
    }

    /** Saturday = 0, Sunday = 1, ..., Friday = 6 */
    fun persianWeekdayIndex(date: LocalDate): Int = when (date.dayOfWeek) {
        DayOfWeek.SATURDAY -> 0
        DayOfWeek.SUNDAY -> 1
        DayOfWeek.MONDAY -> 2
        DayOfWeek.TUESDAY -> 3
        DayOfWeek.WEDNESDAY -> 4
        DayOfWeek.THURSDAY -> 5
        DayOfWeek.FRIDAY -> 6
    }

    fun isFriday(date: LocalDate): Boolean = date.dayOfWeek == DayOfWeek.FRIDAY

    fun seasonFor(j: JalaliDate): PersianSeason = when (j.month) {
        in 1..3 -> PersianSeason.SPRING
        in 4..6 -> PersianSeason.SUMMER
        in 7..9 -> PersianSeason.AUTUMN
        else -> PersianSeason.WINTER
    }

    fun dayOfJalaliYear(j: JalaliDate): Int {
        var total = 0
        for (m in 1 until j.month) {
            total += daysInJalaliMonth(j.year, m)
        }
        return total + j.day
    }

    fun toPersianDigits(input: String): String {
        val sb = StringBuilder(input.length)
        for (ch in input) {
            if (ch in '0'..'9') {
                sb.append(('۰'.code + (ch.code - '0'.code)).toChar())
            } else {
                sb.append(ch)
            }
        }
        return sb.toString()
    }

    fun toEnglishDigits(input: String): String {
        val sb = StringBuilder(input.length)
        for (ch in input) {
            when (ch) {
                in '۰'..'۹' -> sb.append(('0'.code + (ch.code - '۰'.code)).toChar())
                in '٠'..'٩' -> sb.append(('0'.code + (ch.code - '٠'.code)).toChar())
                else -> sb.append(ch)
            }
        }
        return sb.toString()
    }

    fun formatDigits(input: String, isPersian: Boolean): String =
        if (isPersian) toPersianDigits(input) else input

    fun daysUntilJalali(month: Int, day: Int, from: LocalDate = todayGregorian()): Long {
        val todayJ = gregorianToJalali(from)
        var target = jalaliToGregorian(JalaliDate(todayJ.year, month, day))
        if (target.isBefore(from)) {
            target = jalaliToGregorian(JalaliDate(todayJ.year + 1, month, day))
        }
        return ChronoUnit.DAYS.between(from, target)
    }

    fun daysUntilGregorian(month: Int, day: Int, from: LocalDate = todayGregorian()): Long {
        var target = LocalDate.of(from.year, month, day)
        if (target.isBefore(from)) {
            target = LocalDate.of(from.year + 1, month, day)
        }
        return ChronoUnit.DAYS.between(from, target)
    }
}
