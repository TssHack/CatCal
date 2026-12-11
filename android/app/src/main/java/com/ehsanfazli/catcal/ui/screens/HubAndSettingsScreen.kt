package com.ehsanfazli.catcal.ui.screens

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
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.glance.appwidget.updateAll
import com.ehsanfazli.catcal.core.JalaliCalendar
import com.ehsanfazli.catcal.data.AmbientAccent
import com.ehsanfazli.catcal.data.AppSettingsStore
import com.ehsanfazli.catcal.data.AppearanceMode
import com.ehsanfazli.catcal.data.TabrizMetroRepository
import com.ehsanfazli.catcal.ui.components.CatBlobMascot
import com.ehsanfazli.catcal.ui.components.GlassCard
import com.ehsanfazli.catcal.ui.theme.CatCalPalette
import com.ehsanfazli.catcal.widget.CatCalCountdownWidget
import com.ehsanfazli.catcal.widget.CatCalDateWidget
import com.ehsanfazli.catcal.widget.CatCalMetroWidget
import kotlinx.coroutines.launch

@Composable
fun HubAndSettingsScreen(
    settings: AppSettingsStore,
    metroRepo: TabrizMetroRepository,
    isPersian: Boolean,
    isDark: Boolean
) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()

    val nowruzDays = remember { JalaliCalendar.daysUntilJalali(1, 1) }
    val xmasDays = remember { JalaliCalendar.daysUntilGregorian(12, 25) }
    val yaldaDays = remember { JalaliCalendar.daysUntilJalali(9, 30) }
    val sepandDays = remember { JalaliCalendar.daysUntilJalali(11, 29) }

    fun refreshAllWidgets() {
        scope.launch {
            try {
                CatCalDateWidget().updateAll(context)
                CatCalMetroWidget().updateAll(context)
                CatCalCountdownWidget().updateAll(context)
            } catch (_: Exception) {
            }
        }
    }

    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 12.dp, bottom = 112.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        // 1. Live Countdowns Card
        item {
            GlassCard(isDark = isDark) {
                Text(
                    text = if (isPersian) "روزشمار مناسبت‌های مهم" else "Milestone Countdowns",
                    style = MaterialTheme.typography.titleLarge
                )
                Spacer(modifier = Modifier.height(10.dp))
                val items = listOf(
                    Triple("🌸", if (isPersian) "عید نوروز" else "Nowruz", nowruzDays),
                    Triple("🎄", if (isPersian) "کریسمس" else "Christmas", xmasDays),
                    Triple("🍉", if (isPersian) "شب یلدا" else "Yalda Night", yaldaDays),
                    Triple("💖", if (isPersian) "سپندارمذگان" else "Sepandarmazgan", sepandDays)
                )
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    items.chunked(2).forEach { pair ->
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                        ) {
                            pair.forEach { (emoji, title, days) ->
                                Column(
                                    modifier = Modifier
                                        .weight(1f)
                                        .clip(RoundedCornerShape(18.dp))
                                        .background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.5f))
                                        .padding(14.dp)
                                ) {
                                    Text("$emoji $title", style = MaterialTheme.typography.labelLarge)
                                    Spacer(modifier = Modifier.height(4.dp))
                                    Text(
                                        text = if (isPersian) "${JalaliCalendar.toPersianDigits(days.toString())} روز" else "$days days",
                                        style = MaterialTheme.typography.headlineSmall,
                                        color = MaterialTheme.colorScheme.primary
                                    )
                                }
                            }
                        }
                    }
                }
            }
        }

        // 2. Widget Customizer (Station & Countdown)
        item {
            GlassCard(isDark = isDark) {
                Text(
                    text = if (isPersian) "شخصی‌سازی ویجت‌های هوم‌اسکرین" else "Home Screen Widget Settings",
                    style = MaterialTheme.typography.titleLarge
                )
                Spacer(modifier = Modifier.height(4.dp))
                Text(
                    text = if (isPersian) {
                        "ایستگاه مورد نظر برای ویجت مترو تبریز (یا حالت خودکار GPS):"
                    } else {
                        "Monitored station for Tabriz Metro Widget (or Auto GPS):"
                    },
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                Spacer(modifier = Modifier.height(10.dp))
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    val autoSelected = settings.widgetStationIndex == -1
                    Box(
                        modifier = Modifier
                            .clip(RoundedCornerShape(50))
                            .background(
                                if (autoSelected) CatCalPalette.MetroGreen
                                else MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.6f)
                            )
                            .clickable {
                                settings.setWidgetStation(-1)
                                refreshAllWidgets()
                            }
                            .padding(horizontal = 14.dp, vertical = 8.dp)
                    ) {
                        Text(
                            text = if (isPersian) "📍 خودکار (نزدیک‌ترین)" else "📍 Auto Nearest",
                            color = if (autoSelected) Color.White else MaterialTheme.colorScheme.onSurface,
                            style = MaterialTheme.typography.labelLarge
                        )
                    }

                    metroRepo.stations.forEach { st ->
                        val active = settings.widgetStationIndex == st.index
                        Box(
                            modifier = Modifier
                                .clip(RoundedCornerShape(50))
                                .background(
                                    if (active) MaterialTheme.colorScheme.primary
                                    else MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.6f)
                                )
                                .clickable {
                                    settings.setWidgetStation(st.index)
                                    refreshAllWidgets()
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

        // 3. Appearance, Language & Seasonal Effects
        item {
            GlassCard(isDark = isDark) {
                Text(
                    text = if (isPersian) "ظاهر، زبان و افکت فصلی" else "Appearance, Language & Effects",
                    style = MaterialTheme.typography.titleLarge
                )
                Spacer(modifier = Modifier.height(12.dp))

                // Language Toggle
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Text(
                        text = if (isPersian) "زبان فارسی (RTL)" else "Persian Language (RTL)",
                        style = MaterialTheme.typography.bodyLarge
                    )
                    Switch(
                        checked = settings.isPersian,
                        onCheckedChange = { settings.setLanguage(it) }
                    )
                }

                Spacer(modifier = Modifier.height(8.dp))

                // Seasonal Particles Toggle
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Text(
                        text = if (isPersian) "بارش ذرات فصلی (برف/برگ/شکوفه)" else "Seasonal Particles (Snow/Leaves/Blossom)",
                        style = MaterialTheme.typography.bodyLarge
                    )
                    Switch(
                        checked = settings.seasonalParticlesEnabled,
                        onCheckedChange = { settings.setSeasonalParticles(it) }
                    )
                }

                Spacer(modifier = Modifier.height(12.dp))
                Text(
                    text = if (isPersian) "حالت نمایش (پیش‌فرض سیستم):" else "Theme Mode (System Default):",
                    style = MaterialTheme.typography.labelLarge,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                Spacer(modifier = Modifier.height(8.dp))
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    val modes = listOf(
                        AppearanceMode.SYSTEM to (if (isPersian) "سیستم" else "System"),
                        AppearanceMode.LIGHT to (if (isPersian) "روشن" else "Light"),
                        AppearanceMode.DARK to (if (isPersian) "تاریک" else "Dark")
                    )
                    modes.forEach { (mode, label) ->
                        val active = settings.appearanceMode == mode
                        Box(
                            modifier = Modifier
                                .weight(1f)
                                .clip(RoundedCornerShape(14.dp))
                                .background(
                                    if (active) MaterialTheme.colorScheme.primary
                                    else MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.6f)
                                )
                                .clickable { settings.setAppearance(mode) }
                                .padding(vertical = 10.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                text = label,
                                color = if (active) Color.White else MaterialTheme.colorScheme.onSurface,
                                fontWeight = FontWeight.Bold
                            )
                        }
                    }
                }

                Spacer(modifier = Modifier.height(12.dp))
                Text(
                    text = if (isPersian) "هاله رنگی پس‌زمینه (Ambient Glow):" else "Ambient Color Glow:",
                    style = MaterialTheme.typography.labelLarge,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                Spacer(modifier = Modifier.height(8.dp))
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    AmbientAccent.entries.forEach { acc ->
                        val active = settings.ambientAccent == acc
                        Box(
                            modifier = Modifier
                                .clip(RoundedCornerShape(50))
                                .background(
                                    if (active) MaterialTheme.colorScheme.primary
                                    else MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.6f)
                                )
                                .clickable { settings.setAccent(acc) }
                                .padding(horizontal = 12.dp, vertical = 7.dp)
                        ) {
                            Text(
                                text = if (isPersian) acc.labelFa else acc.labelEn,
                                color = if (active) Color.White else MaterialTheme.colorScheme.onSurface,
                                style = MaterialTheme.typography.labelLarge
                            )
                        }
                    }
                }
            }
        }

        // 4. Designer Credit Card
        item {
            GlassCard(isDark = isDark) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = "CatCal Android • v2.5.0",
                            style = MaterialTheme.typography.titleMedium
                        )
                        Text(
                            text = if (isPersian) {
                                "طراحی و توسعه: احسان فضلی (@TssHack)\nمجهز به AndroidLiquidGlass + فونت SF Arabic"
                            } else {
                                "Designed & Built by Ehsan Fazli (@TssHack)\nPowered by AndroidLiquidGlass + SF Arabic"
                            },
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                    CatBlobMascot(size = 64.dp, bodyColor = CatCalPalette.PastelPink)
                }
            }
        }
    }
}
