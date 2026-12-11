package com.ehsanfazli.catcal.ui.screens

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.DirectionsSubway
import androidx.compose.material.icons.rounded.MyLocation
import androidx.compose.material.icons.rounded.SwapHoriz
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.core.content.ContextCompat
import com.ehsanfazli.catcal.core.JalaliCalendar
import com.ehsanfazli.catcal.data.TabrizMetroRepository
import com.ehsanfazli.catcal.ui.components.GlassCard
import com.ehsanfazli.catcal.ui.theme.CatCalPalette

@Composable
fun TabrizMetroScreen(
    metroRepo: TabrizMetroRepository,
    isPersian: Boolean,
    isDark: Boolean
) {
    val context = LocalContext.current
    var userLocation by remember { mutableStateOf<Location?>(null) }
    var selectedStationIdx by remember { mutableIntStateOf(7) } // Abrasan default
    var destStationIdx by remember { mutableIntStateOf(10) }    // Meydan Saat default
    var manualPick by remember { mutableStateOf(false) }
    var hasAskedPerm by remember { mutableStateOf(false) }

    fun fetchLastKnownLocationSilent(): Location? {
        val hasFine = ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
        val hasCoarse = ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
        if (!hasFine && !hasCoarse) return null
        val lm = context.getSystemService(Context.LOCATION_SERVICE) as? LocationManager ?: return null
        val providers = listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER, LocationManager.PASSIVE_PROVIDER)
        return providers.mapNotNull {
            try {
                lm.getLastKnownLocation(it)
            } catch (_: SecurityException) {
                null
            }
        }.minByOrNull { it.accuracy }
    }

    val permissionLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestMultiplePermissions()
    ) { grants ->
        if (grants.values.any { it }) {
            val loc = fetchLastKnownLocationSilent()
            userLocation = loc
            if (!manualPick) {
                metroRepo.nearestStation(loc)?.let { (st, _) ->
                    selectedStationIdx = st.index
                }
            }
        }
    }

    // Silent auto-detect on open (asks once if not granted, never nags!)
    LaunchedEffect(Unit) {
        val loc = fetchLastKnownLocationSilent()
        if (loc != null) {
            userLocation = loc
            if (!manualPick) {
                metroRepo.nearestStation(loc)?.let { (st, _) ->
                    selectedStationIdx = st.index
                }
            }
        } else if (!hasAskedPerm) {
            hasAskedPerm = true
            val hasAny = ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
            if (!hasAny) {
                permissionLauncher.launch(
                    arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION)
                )
            }
        }
    }

    val nearestInfo = remember(userLocation) { metroRepo.nearestStation(userLocation) }
    val currentStation = metroRepo.stations[selectedStationIdx]
    val (toNoor, toEyl) = remember(selectedStationIdx) { metroRepo.nextTrains(selectedStationIdx) }
    val routePlan = remember(selectedStationIdx, destStationIdx, userLocation) {
        metroRepo.planRoute(selectedStationIdx, destStationIdx, userLocation)
    }

    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 12.dp, bottom = 112.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        // 1. Live Next Trains Header Card
        item {
            GlassCard(isDark = isDark) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Box(
                            modifier = Modifier
                                .size(38.dp)
                                .clip(CircleShape)
                                .background(MaterialTheme.colorScheme.primary.copy(alpha = 0.14f)),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(
                                imageVector = Icons.Rounded.DirectionsSubway,
                                contentDescription = null,
                                tint = MaterialTheme.colorScheme.primary
                            )
                        }
                        Spacer(modifier = Modifier.width(10.dp))
                        Column {
                            Text(
                                text = if (isPersian) "مترو تبریز • خط ۱" else "Tabriz Metro • Line 1",
                                style = MaterialTheme.typography.labelLarge,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                            Text(
                                text = if (isPersian) currentStation.nameFa else currentStation.nameEn,
                                style = MaterialTheme.typography.headlineSmall
                            )
                        }
                    }

                    IconButton(onClick = {
                        manualPick = false
                        val loc = fetchLastKnownLocationSilent()
                        userLocation = loc
                        metroRepo.nearestStation(loc)?.let { (st, _) ->
                            selectedStationIdx = st.index
                        }
                    }) {
                        Icon(
                            imageVector = Icons.Rounded.MyLocation,
                            contentDescription = "Nearest Station",
                            tint = MaterialTheme.colorScheme.primary
                        )
                    }
                }

                if (nearestInfo != null) {
                    Spacer(modifier = Modifier.height(6.dp))
                    val distKm = String.format("%.1f", nearestInfo.second / 1000.0)
                    Text(
                        text = if (isPersian) {
                            "📍 نزدیک‌ترین ایستگاه: ${nearestInfo.first.nameFa} (${JalaliCalendar.toPersianDigits(distKm)} کیلومتر)"
                        } else {
                            "📍 Nearest: ${nearestInfo.first.nameEn} ($distKm km)"
                        },
                        style = MaterialTheme.typography.labelMedium,
                        color = CatCalPalette.MetroGreen
                    )
                }

                Spacer(modifier = Modifier.height(14.dp))

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    // Toward Noor
                    Column(
                        modifier = Modifier
                            .weight(1f)
                            .clip(RoundedCornerShape(18.dp))
                            .background(MaterialTheme.colorScheme.primary.copy(alpha = 0.12f))
                            .padding(14.dp)
                    ) {
                        Text(
                            text = if (isPersian) "به سمت نور ⬅️" else "To Noor →",
                            style = MaterialTheme.typography.labelLarge,
                            color = MaterialTheme.colorScheme.primary
                        )
                        Spacer(modifier = Modifier.height(4.dp))
                        Text(
                            text = toNoor?.let { JalaliCalendar.formatDigits(it.timeStr, isPersian) }
                                ?: if (isPersian) "پایان سرویس" else "Closed",
                            style = MaterialTheme.typography.headlineMedium,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Text(
                            text = toNoor?.let {
                                if (isPersian) "${JalaliCalendar.toPersianDigits(it.minutesUntil.toString())} دقیقه دیگر"
                                else "in ${it.minutesUntil} min"
                            } ?: "—",
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }

                    // Toward Eyl-Goli
                    Column(
                        modifier = Modifier
                            .weight(1f)
                            .clip(RoundedCornerShape(18.dp))
                            .background(CatCalPalette.OccasionPurple.copy(alpha = 0.12f))
                            .padding(14.dp)
                    ) {
                        Text(
                            text = if (isPersian) "به سمت ائل گؤلی ➡️" else "To Eyl-Goli ←",
                            style = MaterialTheme.typography.labelLarge,
                            color = CatCalPalette.OccasionPurple
                        )
                        Spacer(modifier = Modifier.height(4.dp))
                        Text(
                            text = toEyl?.let { JalaliCalendar.formatDigits(it.timeStr, isPersian) }
                                ?: if (isPersian) "پایان سرویس" else "Closed",
                            style = MaterialTheme.typography.headlineMedium,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Text(
                            text = toEyl?.let {
                                if (isPersian) "${JalaliCalendar.toPersianDigits(it.minutesUntil.toString())} دقیقه دیگر"
                                else "in ${it.minutesUntil} min"
                            } ?: "—",
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
            }
        }

        // 2. Station Picker Pills
        item {
            GlassCard(isDark = isDark) {
                Text(
                    text = if (isPersian) "انتخاب ایستگاه مبدا (۱۸ ایستگاه)" else "Origin Station (18 Stops)",
                    style = MaterialTheme.typography.titleMedium
                )
                Spacer(modifier = Modifier.height(10.dp))
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    metroRepo.stations.forEach { st ->
                        val active = st.index == selectedStationIdx
                        Box(
                            modifier = Modifier
                                .clip(RoundedCornerShape(50))
                                .background(
                                    if (active) MaterialTheme.colorScheme.primary
                                    else MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.6f)
                                )
                                .clickable {
                                    manualPick = true
                                    selectedStationIdx = st.index
                                }
                                .padding(horizontal = 14.dp, vertical = 8.dp)
                        ) {
                            Text(
                                text = if (isPersian) st.nameFa else st.nameEn,
                                color = if (active) Color.White else MaterialTheme.colorScheme.onSurface,
                                style = MaterialTheme.typography.labelLarge
                            )
                        }
                    }
                }
            }
        }

        // 3. Interactive Offline Geo Vector Map of Tabriz Metro Line 1
        item {
            GlassCard(isDark = isDark) {
                Text(
                    text = if (isPersian) "نقشه زنده خط ۱ مترو تبریز" else "Tabriz Metro Line 1 Live Map",
                    style = MaterialTheme.typography.titleMedium
                )
                Spacer(modifier = Modifier.height(10.dp))

                val primaryColor = MaterialTheme.colorScheme.primary
                val mutedLine = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.25f)

                Canvas(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(185.dp)
                        .clip(RoundedCornerShape(18.dp))
                        .background(if (isDark) Color(0xFF141418) else Color(0xFFF3F6FA))
                        .padding(14.dp)
                ) {
                    val pts = metroRepo.polylinePoints
                    if (pts.isEmpty()) return@Canvas
                    val minLat = pts.minOf { it.first }
                    val maxLat = pts.maxOf { it.first }
                    val minLng = pts.minOf { it.second }
                    val maxLng = pts.maxOf { it.second }

                    fun toScreen(lat: Double, lng: Double): Offset {
                        val nx = ((lng - minLng) / (maxLng - minLng).coerceAtLeast(0.0001)).toFloat()
                        val ny = 1f - ((lat - minLat) / (maxLat - minLat).coerceAtLeast(0.0001)).toFloat()
                        return Offset(nx * size.width, ny * size.height)
                    }

                    val fullPath = Path()
                    pts.forEachIndexed { idx, (lat, lng) ->
                        val p = toScreen(lat, lng)
                        if (idx == 0) fullPath.moveTo(p.x, p.y) else fullPath.lineTo(p.x, p.y)
                    }
                    drawPath(
                        fullPath,
                        color = mutedLine,
                        style = Stroke(width = 7f, cap = StrokeCap.Round, join = StrokeJoin.Round)
                    )

                    // Highlight active route segment between origin & destination
                    val lo = minOf(selectedStationIdx, destStationIdx)
                    val hi = maxOf(selectedStationIdx, destStationIdx)
                    val segPath = Path()
                    for (i in lo..hi) {
                        val st = metroRepo.stations[i]
                        val p = toScreen(st.lat, st.lng)
                        if (i == lo) segPath.moveTo(p.x, p.y) else segPath.lineTo(p.x, p.y)
                    }
                    drawPath(
                        segPath,
                        color = primaryColor,
                        style = Stroke(width = 10f, cap = StrokeCap.Round, join = StrokeJoin.Round)
                    )

                    // Draw all 18 stations
                    metroRepo.stations.forEach { st ->
                        val p = toScreen(st.lat, st.lng)
                        val isOrigin = st.index == selectedStationIdx
                        val isDest = st.index == destStationIdx
                        val radius = when {
                            isOrigin || isDest -> 9.5f
                            else -> 4.5f
                        }
                        val col = when {
                            isOrigin -> CatCalPalette.MetroGreen
                            isDest -> CatCalPalette.HolidayRed
                            st.index in lo..hi -> primaryColor
                            else -> Color.Gray
                        }
                        drawCircle(Color.White, radius = radius + 2.5f, center = p)
                        drawCircle(col, radius = radius, center = p)
                    }
                }

                Spacer(modifier = Modifier.height(10.dp))

                // Destination Picker + Route Summary
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Text(
                        text = if (isPersian) "مقصد: ${metroRepo.stations[destStationIdx].nameFa}" else "Destination: ${metroRepo.stations[destStationIdx].nameEn}",
                        style = MaterialTheme.typography.labelLarge
                    )
                    IconButton(onClick = {
                        val tmp = selectedStationIdx
                        selectedStationIdx = destStationIdx
                        destStationIdx = tmp
                        manualPick = true
                    }) {
                        Icon(Icons.Rounded.SwapHoriz, contentDescription = "Swap")
                    }
                }

                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    metroRepo.stations.forEach { st ->
                        val active = st.index == destStationIdx
                        Box(
                            modifier = Modifier
                                .clip(RoundedCornerShape(50))
                                .background(
                                    if (active) CatCalPalette.HolidayRed
                                    else MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.6f)
                                )
                                .clickable { destStationIdx = st.index }
                                .padding(horizontal = 12.dp, vertical = 6.dp)
                        ) {
                            Text(
                                text = if (isPersian) st.nameFa else st.nameEn,
                                color = if (active) Color.White else MaterialTheme.colorScheme.onSurface,
                                fontSize = 12.sp,
                                fontWeight = FontWeight.SemiBold
                            )
                        }
                    }
                }

                Spacer(modifier = Modifier.height(12.dp))
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(16.dp))
                        .background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.45f))
                        .padding(12.dp),
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Column {
                        Text(
                            text = if (isPersian) "ایستگاه‌ها" else "Stops",
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Text(
                            text = JalaliCalendar.formatDigits("${routePlan.stopsCount}", isPersian),
                            style = MaterialTheme.typography.titleMedium
                        )
                    }
                    Column {
                        Text(
                            text = if (isPersian) "زمان حرکت" else "Ride Time",
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Text(
                            text = if (isPersian) "${JalaliCalendar.toPersianDigits(routePlan.rideMinutes.toString())} دقیقه" else "${routePlan.rideMinutes} min",
                            style = MaterialTheme.typography.titleMedium
                        )
                    }
                    Column {
                        Text(
                            text = if (isPersian) "کل سفر" else "Total ETA",
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        val total = routePlan.rideMinutes + routePlan.waitMinutes + routePlan.walkMinutes
                        Text(
                            text = if (isPersian) "${JalaliCalendar.toPersianDigits(total.toString())} دقیقه" else "$total min",
                            style = MaterialTheme.typography.titleMedium,
                            color = MaterialTheme.colorScheme.primary
                        )
                    }
                }
            }
        }
    }
}
