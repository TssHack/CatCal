package com.ehsanfazli.catcal.data

import android.content.Context
import android.location.Location
import com.ehsanfazli.catcal.core.JalaliCalendar
import org.json.JSONObject
import java.time.DayOfWeek
import java.time.LocalTime
import kotlin.math.abs
import kotlin.math.atan2
import kotlin.math.cos
import kotlin.math.sin
import kotlin.math.sqrt

data class MetroStation(
    val index: Int,
    val id: String,
    val nameFa: String,
    val nameEn: String,
    val lat: Double,
    val lng: Double,
    val fwdOffsetMin: Int,
    val revOffsetMin: Int
)

data class MetroNextTrain(
    val timeStr: String,
    val minutesUntil: Int
)

data class MetroRoutePlan(
    val from: MetroStation,
    val to: MetroStation,
    val stopsCount: Int,
    val rideMinutes: Int,
    val waitMinutes: Int,
    val walkMinutes: Int,
    val nextDeparture: String,
    val directionLabelFa: String,
    val directionLabelEn: String
)

class TabrizMetroRepository(private val context: Context) {
    val stations: List<MetroStation> = defaultStations
    val polylinePoints: List<Pair<Double, Double>> = loadPolyline()

    private fun loadPolyline(): List<Pair<Double, Double>> {
        return try {
            val text = context.assets.open("tabriz_metro_geo.json").bufferedReader().use { it.readText() }
            val root = JSONObject(text)
            val route = root.optJSONArray("route_polyline") ?: root.optJSONArray("polyline")
            val pts = mutableListOf<Pair<Double, Double>>()
            if (route != null) {
                for (i in 0 until route.length()) {
                    val item = route.optJSONArray(i)
                    if (item != null && item.length() >= 2) {
                        pts.add(item.getDouble(0) to item.getDouble(1))
                    } else {
                        val obj = route.optJSONObject(i)
                        if (obj != null) {
                            pts.add(obj.optDouble("lat") to obj.optDouble("lng"))
                        }
                    }
                }
            }
            if (pts.isEmpty()) stations.map { it.lat to it.lng } else pts
        } catch (_: Exception) {
            stations.map { it.lat to it.lng }
        }
    }

    fun nextTrains(
        stationIndex: Int,
        now: LocalTime = LocalTime.now(JalaliCalendar.tehranZone),
        isHolidayOrFriday: Boolean = JalaliCalendar.todayGregorian().dayOfWeek == DayOfWeek.FRIDAY
    ): Pair<MetroNextTrain?, MetroNextTrain?> {
        val st = stations[stationIndex.coerceIn(0, stations.lastIndex)]
        val nowMin = now.hour * 60 + now.minute
        val step = if (isHolidayOrFriday) 16 else 15

        val firstNoor = (if (isHolidayOrFriday) 7 * 60 + 30 else 5 * 60 + 55) + st.fwdOffsetMin
        val lastNoor = (if (isHolidayOrFriday) 20 * 60 + 18 else 20 * 60 + 40) + st.fwdOffsetMin
        val firstEyl = (if (isHolidayOrFriday) 7 * 60 + 40 else 6 * 60 + 15) + st.revOffsetMin
        val lastEyl = (if (isHolidayOrFriday) 20 * 60 + 44 else 21 * 60 + 15) + st.revOffsetMin

        val toNoor = findNext(nowMin, firstNoor, lastNoor, step)
        val toEyl = findNext(nowMin, firstEyl, lastEyl, step)
        return toNoor to toEyl
    }

    private fun findNext(nowMin: Int, first: Int, last: Int, step: Int): MetroNextTrain? {
        if (nowMin > last) return null
        var t = first
        while (t < nowMin) t += step
        if (t > last) return null
        val formatted = String.format("%02d:%02d", t / 60, t % 60)
        return MetroNextTrain(formatted, (t - nowMin).coerceAtLeast(0))
    }

    fun nearestStation(location: Location?): Pair<MetroStation, Double>? {
        if (location == null) return null
        var best = stations[7]
        var bestDist = Double.MAX_VALUE
        for (st in stations) {
            val d = haversineMeters(location.latitude, location.longitude, st.lat, st.lng)
            if (d < bestDist) {
                bestDist = d
                best = st
            }
        }
        return best to bestDist
    }

    fun planRoute(fromIndex: Int, toIndex: Int, userLocation: Location?): MetroRoutePlan {
        val from = stations[fromIndex.coerceIn(0, stations.lastIndex)]
        val to = stations[toIndex.coerceIn(0, stations.lastIndex)]
        val stops = abs(to.index - from.index)
        val goingToNoor = to.index >= from.index
        val rideMin = abs(to.fwdOffsetMin - from.fwdOffsetMin)
        val (toNoor, toEyl) = nextTrains(from.index)
        val chosen = if (goingToNoor) toNoor else toEyl
        val walkMin = userLocation?.let {
            val distM = haversineMeters(it.latitude, it.longitude, from.lat, from.lng)
            (distM / 78.0).toInt().coerceIn(1, 60)
        } ?: 0

        return MetroRoutePlan(
            from = from,
            to = to,
            stopsCount = stops,
            rideMinutes = rideMin,
            waitMinutes = chosen?.minutesUntil ?: 0,
            walkMinutes = walkMin,
            nextDeparture = chosen?.timeStr ?: "—",
            directionLabelFa = if (goingToNoor) "به سمت نور" else "به سمت ائل گؤلی",
            directionLabelEn = if (goingToNoor) "Toward Noor" else "Toward Eyl-Goli"
        )
    }

    companion object {
        fun haversineMeters(lat1: Double, lon1: Double, lat2: Double, lon2: Double): Double {
            val r = 6371000.0
            val dLat = Math.toRadians(lat2 - lat1)
            val dLon = Math.toRadians(lon2 - lon1)
            val a = sin(dLat / 2) * sin(dLat / 2) +
                cos(Math.toRadians(lat1)) * cos(Math.toRadians(lat2)) *
                sin(dLon / 2) * sin(dLon / 2)
            return r * 2 * atan2(sqrt(a), sqrt(1 - a))
        }

        val defaultStations: List<MetroStation> = listOf(
            MetroStation(0, "eyl_goli", "ائل گؤلی", "Eyl-Goli", 38.0200988, 46.3636592, 0, 35),
            MetroStation(1, "sahand", "سهند", "Sahand", 38.0299908, 46.3607778, 2, 33),
            MetroStation(2, "emam_reza", "امام رضا (ع)", "Imam Reza", 38.0401212, 46.3555687, 4, 31),
            MetroStation(3, "khayyam", "خیام", "Khayyam", 38.0470381, 46.3519889, 6, 29),
            MetroStation(4, "29_bahman", "۲۹ بهمن", "29 Bahman", 38.0542667, 46.3469691, 8, 27),
            MetroStation(5, "shahriar", "استاد شهریار", "Ostad Shahriar", 38.0606209, 46.3409655, 10, 25),
            MetroStation(6, "daneshgah", "دانشگاه", "University", 38.0643922, 46.3301444, 12, 23),
            MetroStation(7, "abrasan", "آبرسان", "Abrasan", 38.0671693, 46.3203838, 14, 21),
            MetroStation(8, "salar_melli", "سالار ملی (قطب)", "Salar Melli", 38.0694219, 46.3128293, 16, 19),
            MetroStation(9, "beheshti", "شهید بهشتی", "Shahid Beheshti", 38.0717971, 46.3047819, 18, 17),
            MetroStation(10, "meydan_saat", "میدان ساعت", "Saat Square", 38.0740624, 46.2969295, 20, 14),
            MetroStation(11, "meydan_kohan", "میدان کهن", "Kohan Square", 38.0765646, 46.2890562, 23, 12),
            MetroStation(12, "qonqa", "قونقا", "Qonqa", 38.0762430, 46.2792660, 25, 10),
            MetroStation(13, "gazran", "گازران", "Gazran", 38.0675882, 46.2713800, 27, 8),
            MetroStation(14, "laleh", "لاله", "Laleh", 38.0632221, 46.2617062, 29, 6),
            MetroStation(15, "emam_hossein", "امام حسین (ع)", "Imam Hossein", 38.0564401, 46.2479398, 31, 4),
            MetroStation(16, "bakri", "شهید باکری", "Shahid Bakri", 38.0541455, 46.2407376, 33, 2),
            MetroStation(17, "noor", "نور", "Noor", 38.0517160, 46.2312823, 35, 0)
        )
    }
}
