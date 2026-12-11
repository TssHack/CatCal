package com.ehsanfazli.catcal.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.ChevronLeft
import androidx.compose.material.icons.rounded.ChevronRight
import androidx.compose.material.icons.rounded.Today
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.ehsanfazli.catcal.core.JalaliCalendar
import com.ehsanfazli.catcal.core.JalaliDate
import com.ehsanfazli.catcal.data.HolidayRepository
import com.ehsanfazli.catcal.ui.components.CatBlobMascot
import com.ehsanfazli.catcal.ui.components.GlassCard
import com.ehsanfazli.catcal.ui.theme.CatCalPalette
import java.time.format.DateTimeFormatter
import java.util.Locale

@Composable
fun CalendarScreen(
    holidayRepo: HolidayRepository,
    isPersian: Boolean,
    isDark: Boolean
) {
    val todayJ = remember { JalaliCalendar.todayJalali() }
    var displayYear by remember { mutableIntStateOf(todayJ.year) }
    var displayMonth by remember { mutableIntStateOf(todayJ.month) }
    var selectedDate by remember { mutableStateOf(todayJ) }

    val selectedGregorian = remember(selectedDate) { JalaliCalendar.jalaliToGregorian(selectedDate) }
    val selectedWeekdayIdx = remember(selectedGregorian) { JalaliCalendar.persianWeekdayIndex(selectedGregorian) }
    val selectedOfficial = remember(selectedDate) { holidayRepo.officialHoliday(selectedDate) }
    val selectedCultural = remember(selectedDate, selectedGregorian) {
        holidayRepo.culturalOccasions(selectedDate, selectedGregorian)
    }
    val monthOccasions = remember(displayYear, displayMonth) {
        holidayRepo.occasionsForMonth(displayYear, displayMonth)
    }

    val gregFormatter = remember { DateTimeFormatter.ofPattern("d MMMM yyyy", Locale.ENGLISH) }
    val season = remember(selectedDate) { JalaliCalendar.seasonFor(selectedDate) }

    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 12.dp, bottom = 112.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        // 1. Hero Header Card with Interactive Cat-Blob Mascot
        item {
            GlassCard(isDark = isDark) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = if (isPersian) {
                                "${season.emoji} ${JalaliCalendar.weekdayFullFa[selectedWeekdayIdx]}"
                            } else {
                                "${season.emoji} ${JalaliCalendar.weekdayFullEn[selectedWeekdayIdx]}"
                            },
                            style = MaterialTheme.typography.labelLarge,
                            color = MaterialTheme.colorScheme.primary
                        )
                        Spacer(modifier = Modifier.height(2.dp))
                        Text(
                            text = if (isPersian) {
                                "${JalaliCalendar.toPersianDigits(selectedDate.day.toString())} ${JalaliCalendar.monthNamesFa[selectedDate.month - 1]} ${JalaliCalendar.toPersianDigits(selectedDate.year.toString())}"
                            } else {
                                "${selectedDate.day} ${JalaliCalendar.monthNamesEn[selectedDate.month - 1]} ${selectedDate.year}"
                            },
                            style = MaterialTheme.typography.headlineMedium,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Spacer(modifier = Modifier.height(2.dp))
                        Text(
                            text = gregFormatter.format(selectedGregorian),
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                    CatBlobMascot(
                        size = 76.dp,
                        bodyColor = if (holidayRepo.isHoliday(selectedDate, selectedGregorian)) {
                            CatCalPalette.PastelPink
                        } else {
                            CatCalPalette.PastelSky
                        }
                    )
                }

                // Selected Day Occasions Chips
                if (selectedOfficial != null || selectedCultural.isNotEmpty()) {
                    Spacer(modifier = Modifier.height(10.dp))
                    Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                        selectedOfficial?.let { hol ->
                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .clip(RoundedCornerShape(14.dp))
                                    .background(CatCalPalette.HolidayRed.copy(alpha = 0.12f))
                                    .padding(horizontal = 12.dp, vertical = 8.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Text(
                                    text = "🔴 ${hol.titleFa}",
                                    style = MaterialTheme.typography.labelLarge,
                                    color = CatCalPalette.HolidayRed
                                )
                            }
                        }
                        selectedCultural.forEach { occ ->
                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .clip(RoundedCornerShape(14.dp))
                                    .background(CatCalPalette.OccasionPurple.copy(alpha = 0.12f))
                                    .padding(horizontal = 12.dp, vertical = 8.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Text(
                                    text = "${occ.emoji} ${if (isPersian) occ.titleFa else occ.titleEn}",
                                    style = MaterialTheme.typography.labelLarge,
                                    color = MaterialTheme.colorScheme.secondary
                                )
                            }
                        }
                    }
                }
            }
        }

        // 2. Jalali Month Grid
        item {
            GlassCard(isDark = isDark) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    IconButton(onClick = {
                        if (displayMonth == 1) {
                            displayMonth = 12
                            displayYear -= 1
                        } else {
                            displayMonth -= 1
                        }
                    }) {
                        Icon(
                            imageVector = if (isPersian) Icons.Rounded.ChevronRight else Icons.Rounded.ChevronLeft,
                            contentDescription = "Previous Month"
                        )
                    }

                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Text(
                            text = if (isPersian) {
                                "${JalaliCalendar.monthNamesFa[displayMonth - 1]} ${JalaliCalendar.toPersianDigits(displayYear.toString())}"
                            } else {
                                "${JalaliCalendar.monthNamesEn[displayMonth - 1]} $displayYear"
                            },
                            style = MaterialTheme.typography.titleLarge
                        )
                        if (displayYear != todayJ.year || displayMonth != todayJ.month) {
                            Spacer(modifier = Modifier.width(6.dp))
                            IconButton(
                                onClick = {
                                    displayYear = todayJ.year
                                    displayMonth = todayJ.month
                                    selectedDate = todayJ
                                },
                                modifier = Modifier.size(30.dp)
                            ) {
                                Icon(
                                    imageVector = Icons.Rounded.Today,
                                    contentDescription = "Today",
                                    tint = MaterialTheme.colorScheme.primary,
                                    modifier = Modifier.size(18.dp)
                                )
                            }
                        }
                    }

                    IconButton(onClick = {
                        if (displayMonth == 12) {
                            displayMonth = 1
                            displayYear += 1
                        } else {
                            displayMonth += 1
                        }
                    }) {
                        Icon(
                            imageVector = if (isPersian) Icons.Rounded.ChevronLeft else Icons.Rounded.ChevronRight,
                            contentDescription = "Next Month"
                        )
                    }
                }

                Spacer(modifier = Modifier.height(8.dp))

                // Weekday headers
                val headers = if (isPersian) JalaliCalendar.weekdayShortFa else JalaliCalendar.weekdayShortEn
                Row(modifier = Modifier.fillMaxWidth()) {
                    headers.forEachIndexed { idx, label ->
                        Text(
                            text = label,
                            modifier = Modifier.weight(1f),
                            textAlign = TextAlign.Center,
                            style = MaterialTheme.typography.labelMedium,
                            color = if (idx == 6) CatCalPalette.HolidayRed else MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }

                Spacer(modifier = Modifier.height(8.dp))

                val firstOfMonth = JalaliDate(displayYear, displayMonth, 1)
                val firstOffset = JalaliCalendar.persianWeekdayIndex(JalaliCalendar.jalaliToGregorian(firstOfMonth))
                val daysInMonth = JalaliCalendar.daysInJalaliMonth(displayYear, displayMonth)
                val totalCells = ((firstOffset + daysInMonth + 6) / 7) * 7

                Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    for (row in 0 until (totalCells / 7)) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.spacedBy(4.dp)
                        ) {
                            for (col in 0 until 7) {
                                val cellIndex = row * 7 + col
                                val dayNum = cellIndex - firstOffset + 1
                                if (dayNum !in 1..daysInMonth) {
                                    Box(modifier = Modifier.weight(1f).aspectRatio(1f))
                                } else {
                                    val cellJ = JalaliDate(displayYear, displayMonth, dayNum)
                                    val cellG = JalaliCalendar.jalaliToGregorian(cellJ)
                                    val isToday = cellJ == todayJ
                                    val isSelected = cellJ == selectedDate
                                    val isHol = holidayRepo.isHoliday(cellJ, cellG)
                                    val hasCultural = holidayRepo.culturalOccasions(cellJ, cellG).isNotEmpty()

                                    val bg = when {
                                        isSelected -> MaterialTheme.colorScheme.primary
                                        isToday -> MaterialTheme.colorScheme.primary.copy(alpha = 0.16f)
                                        isHol -> CatCalPalette.HolidayRed.copy(alpha = 0.08f)
                                        else -> Color.Transparent
                                    }

                                    val txtColor = when {
                                        isSelected -> Color.White
                                        isHol -> CatCalPalette.HolidayRed
                                        else -> MaterialTheme.colorScheme.onSurface
                                    }

                                    Box(
                                        modifier = Modifier
                                            .weight(1f)
                                            .aspectRatio(1f)
                                            .clip(CircleShape)
                                            .background(bg)
                                            .then(
                                                if (isToday && !isSelected) {
                                                    Modifier.border(
                                                        1.5.dp,
                                                        MaterialTheme.colorScheme.primary,
                                                        CircleShape
                                                    )
                                                } else Modifier
                                            )
                                            .clickable { selectedDate = cellJ },
                                        contentAlignment = Alignment.Center
                                    ) {
                                        Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                            Text(
                                                text = JalaliCalendar.formatDigits(dayNum.toString(), isPersian),
                                                fontSize = 14.sp,
                                                fontWeight = if (isToday || isSelected) FontWeight.Bold else FontWeight.Medium,
                                                color = txtColor
                                            )
                                            if (hasCultural || holidayRepo.officialHoliday(cellJ) != null) {
                                                Box(
                                                    modifier = Modifier
                                                        .size(4.dp)
                                                        .clip(CircleShape)
                                                        .background(
                                                            when {
                                                                isSelected -> Color.White
                                                                isHol -> CatCalPalette.HolidayRed
                                                                else -> CatCalPalette.OccasionPurple
                                                            }
                                                        )
                                                )
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // 3. Monthly Official Holidays + Cultural Occasions Card
        item {
            GlassCard(isDark = isDark) {
                Text(
                    text = if (isPersian) {
                        "مناسبت‌ها و تعطیلات ${JalaliCalendar.monthNamesFa[displayMonth - 1]}"
                    } else {
                        "Holidays & Occasions — ${JalaliCalendar.monthNamesEn[displayMonth - 1]}"
                    },
                    style = MaterialTheme.typography.titleMedium
                )
                Spacer(modifier = Modifier.height(10.dp))
                if (monthOccasions.isEmpty()) {
                    Text(
                        text = if (isPersian) "مناسبتی برای این ماه ثبت نشده است." else "No occasions this month.",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                } else {
                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        monthOccasions.forEach { (dayNum, title) ->
                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .clip(RoundedCornerShape(14.dp))
                                    .background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.45f))
                                    .clickable {
                                        selectedDate = JalaliDate(displayYear, displayMonth, dayNum)
                                    }
                                    .padding(horizontal = 12.dp, vertical = 9.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Box(
                                    modifier = Modifier
                                        .size(30.dp)
                                        .clip(CircleShape)
                                        .background(
                                            if (title.startsWith("🔴")) CatCalPalette.HolidayRed.copy(alpha = 0.16f)
                                            else CatCalPalette.OccasionPurple.copy(alpha = 0.16f)
                                        ),
                                    contentAlignment = Alignment.Center
                                ) {
                                    Text(
                                        text = JalaliCalendar.formatDigits(dayNum.toString(), isPersian),
                                        style = MaterialTheme.typography.labelLarge,
                                        color = if (title.startsWith("🔴")) CatCalPalette.HolidayRed else CatCalPalette.OccasionPurple
                                    )
                                }
                                Spacer(modifier = Modifier.width(10.dp))
                                Text(
                                    text = title,
                                    style = MaterialTheme.typography.bodyMedium,
                                    color = MaterialTheme.colorScheme.onSurface
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}
