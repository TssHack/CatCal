package com.ehsanfazli.catcal.widget

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import androidx.compose.runtime.Composable
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.core.content.ContextCompat
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.GlanceTheme
import androidx.glance.action.actionStartActivity
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.layout.Alignment
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import com.ehsanfazli.catcal.MainActivity
import com.ehsanfazli.catcal.core.JalaliCalendar
import com.ehsanfazli.catcal.data.TabrizMetroRepository
import java.time.format.DateTimeFormatter
import java.util.Locale

// ============================================================================
// 1. Persian Calendar Home Screen Widget
// ============================================================================
class CatCalDateWidget : GlanceAppWidget() {
    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val todayG = JalaliCalendar.todayGregorian()
        val todayJ = JalaliCalendar.gregorianToJalali(todayG)
        val weekday = JalaliCalendar.weekdayFullFa[JalaliCalendar.persianWeekdayIndex(todayG)]
        val season = JalaliCalendar.seasonFor(todayJ)
        val gregStr = DateTimeFormatter.ofPattern("d MMM yyyy", Locale.ENGLISH).format(todayG)

        provideContent {
            GlanceTheme {
                DateWidgetBody(
                    day = JalaliCalendar.toPersianDigits(todayJ.day.toString()),
                    monthYear = "${JalaliCalendar.monthNamesFa[todayJ.month - 1]} ${JalaliCalendar.toPersianDigits(todayJ.year.toString())}",
                    weekday = "${season.emoji} $weekday",
                    gregStr = gregStr
                )
            }
        }
    }
}

@Composable
private fun DateWidgetBody(
    day: String,
    monthYear: String,
    weekday: String,
    gregStr: String
) {
    Column(
        modifier = GlanceModifier
            .fillMaxSize()
            .cornerRadius(22.dp)
            .background(GlanceTheme.colors.surface)
            .clickable(actionStartActivity<MainActivity>())
            .padding(14.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalAlignment = Alignment.End
    ) {
        Text(
            text = "CatCal • $weekday",
            style = TextStyle(
                color = GlanceTheme.colors.primary,
                fontSize = 11.sp,
                fontWeight = FontWeight.Bold
            )
        )
        Spacer(GlanceModifier.height(4.dp))
        Text(
            text = day,
            style = TextStyle(
                color = GlanceTheme.colors.onSurface,
                fontSize = 34.sp,
                fontWeight = FontWeight.Bold
            )
        )
        Text(
            text = monthYear,
            style = TextStyle(
                color = GlanceTheme.colors.onSurface,
                fontSize = 14.sp,
                fontWeight = FontWeight.Bold
            )
        )
        Text(
            text = gregStr,
            style = TextStyle(
                color = GlanceTheme.colors.onSurfaceVariant,
                fontSize = 11.sp
            )
        )
    }
}

class CatCalDateWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = CatCalDateWidget()
}

// ============================================================================
// 2. Customizable Tabriz Metro Live Widget (Auto-Nearest GPS or Fixed Station)
// ============================================================================
class CatCalMetroWidget : GlanceAppWidget() {
    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val prefs = context.getSharedPreferences("catcal_prefs", Context.MODE_PRIVATE)
        val savedIdx = prefs.getInt("widget_station_index", -1)
        val metroRepo = TabrizMetroRepository(context)

        var stationIdx = savedIdx
        var isAutoGps = false

        if (stationIdx < 0) {
            val loc = getSilentLastLocation(context)
            val nearest = metroRepo.nearestStation(loc)
            if (nearest != null) {
                stationIdx = nearest.first.index
                isAutoGps = true
            } else {
                stationIdx = 7 // Abrasan default
            }
        }

        val st = metroRepo.stations[stationIdx.coerceIn(0, metroRepo.stations.lastIndex)]
        val (toNoor, toEyl) = metroRepo.nextTrains(st.index)
        val noorStr = toNoor?.let { JalaliCalendar.toPersianDigits(it.timeStr) } ?: "پایان"
        val eylStr = toEyl?.let { JalaliCalendar.toPersianDigits(it.timeStr) } ?: "پایان"

        provideContent {
            GlanceTheme {
                MetroWidgetBody(
                    stationName = "${if (isAutoGps) "📍" else "🚇"} ${st.nameFa}",
                    toNoor = noorStr,
                    toEyl = eylStr
                )
            }
        }
    }

    private fun getSilentLastLocation(context: Context): Location? {
        val hasCoarse = ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
        if (!hasCoarse) return null
        val lm = context.getSystemService(Context.LOCATION_SERVICE) as? LocationManager ?: return null
        return listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER, LocationManager.PASSIVE_PROVIDER)
            .mapNotNull {
                try {
                    lm.getLastKnownLocation(it)
                } catch (_: SecurityException) {
                    null
                }
            }
            .minByOrNull { it.accuracy }
    }
}

@Composable
private fun MetroWidgetBody(
    stationName: String,
    toNoor: String,
    toEyl: String
) {
    Column(
        modifier = GlanceModifier
            .fillMaxSize()
            .cornerRadius(22.dp)
            .background(GlanceTheme.colors.surface)
            .clickable(actionStartActivity<MainActivity>())
            .padding(14.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = "مترو تبریز • $stationName",
            style = TextStyle(
                color = GlanceTheme.colors.primary,
                fontSize = 12.sp,
                fontWeight = FontWeight.Bold
            )
        )
        Spacer(GlanceModifier.height(10.dp))
        Row(modifier = GlanceModifier.fillMaxWidth()) {
            Column(modifier = GlanceModifier.defaultWeight()) {
                Text(
                    text = "به نور",
                    style = TextStyle(color = GlanceTheme.colors.onSurfaceVariant, fontSize = 11.sp)
                )
                Text(
                    text = toNoor,
                    style = TextStyle(
                        color = GlanceTheme.colors.onSurface,
                        fontSize = 20.sp,
                        fontWeight = FontWeight.Bold
                    )
                )
            }
            Column(modifier = GlanceModifier.defaultWeight(), horizontalAlignment = Alignment.End) {
                Text(
                    text = "به ائل گؤلی",
                    style = TextStyle(color = GlanceTheme.colors.onSurfaceVariant, fontSize = 11.sp)
                )
                Text(
                    text = toEyl,
                    style = TextStyle(
                        color = GlanceTheme.colors.onSurface,
                        fontSize = 20.sp,
                        fontWeight = FontWeight.Bold
                    )
                )
            }
        }
    }
}

class CatCalMetroWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = CatCalMetroWidget()
}

// ============================================================================
// 3. Countdown Home Screen Widget (Nowruz & Christmas)
// ============================================================================
class CatCalCountdownWidget : GlanceAppWidget() {
    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val nowruz = JalaliCalendar.toPersianDigits(JalaliCalendar.daysUntilJalali(1, 1).toString())
        val xmas = JalaliCalendar.toPersianDigits(JalaliCalendar.daysUntilGregorian(12, 25).toString())

        provideContent {
            GlanceTheme {
                Column(
                    modifier = GlanceModifier
                        .fillMaxSize()
                        .cornerRadius(22.dp)
                        .background(GlanceTheme.colors.surface)
                        .clickable(actionStartActivity<MainActivity>())
                        .padding(14.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "CatCal • روزشمار",
                        style = TextStyle(
                            color = GlanceTheme.colors.primary,
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold
                        )
                    )
                    Spacer(GlanceModifier.height(6.dp))
                    Text(
                        text = "🌸 نوروز: $nowruz روز",
                        style = TextStyle(
                            color = GlanceTheme.colors.onSurface,
                            fontSize = 16.sp,
                            fontWeight = FontWeight.Bold
                        )
                    )
                    Spacer(GlanceModifier.height(4.dp))
                    Text(
                        text = "🎄 کریسمس: $xmas روز",
                        style = TextStyle(
                            color = GlanceTheme.colors.onSurfaceVariant,
                            fontSize = 13.sp,
                            fontWeight = FontWeight.Medium
                        )
                    )
                }
            }
        }
    }
}

class CatCalCountdownWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = CatCalCountdownWidget()
}
