package com.ehsanfazli.catcal

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.CalendarMonth
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.DirectionsSubway
import androidx.compose.material.icons.rounded.Widgets
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.unit.LayoutDirection
import com.ehsanfazli.catcal.core.JalaliCalendar
import com.ehsanfazli.catcal.core.PersianSeason
import com.ehsanfazli.catcal.data.AmbientAccent
import com.ehsanfazli.catcal.data.AppSettingsStore
import com.ehsanfazli.catcal.data.HolidayRepository
import com.ehsanfazli.catcal.data.TabrizMetroRepository
import com.ehsanfazli.catcal.ui.components.CatTabItem
import com.ehsanfazli.catcal.ui.components.LiquidGlassFloatingTabBar
import com.ehsanfazli.catcal.ui.components.SeasonalParticlesOverlay
import com.ehsanfazli.catcal.ui.screens.CalendarScreen
import com.ehsanfazli.catcal.ui.screens.HubAndSettingsScreen
import com.ehsanfazli.catcal.ui.screens.TabrizMetroScreen
import com.ehsanfazli.catcal.ui.screens.TasksScreen
import com.ehsanfazli.catcal.ui.theme.CatCalPalette
import com.ehsanfazli.catcal.ui.theme.CatCalTheme
import com.kyant.backdrop.backdrops.layerBackdrop
import com.kyant.backdrop.backdrops.rememberLayerBackdrop

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()

        val settings = AppSettingsStore(applicationContext)
        val holidayRepo = HolidayRepository(applicationContext)
        val metroRepo = TabrizMetroRepository(applicationContext)

        setContent {
            CatCalTheme(appearanceMode = settings.appearanceMode) { isDark ->
                val layoutDir = if (settings.isPersian) LayoutDirection.Rtl else LayoutDirection.Ltr
                CompositionLocalProvider(LocalLayoutDirection provides layoutDir) {
                    var selectedTab by remember { mutableIntStateOf(0) }
                    val backdrop = rememberLayerBackdrop()
                    val todaySeason = remember { JalaliCalendar.seasonFor(JalaliCalendar.todayJalali()) }

                    val tabs = remember {
                        listOf(
                            CatTabItem("تقویم", "Calendar", Icons.Rounded.CalendarMonth),
                            CatTabItem("مترو", "Metro", Icons.Rounded.DirectionsSubway),
                            CatTabItem("کارها", "Tasks", Icons.Rounded.CheckCircle),
                            CatTabItem("ابزارها", "Hub", Icons.Rounded.Widgets)
                        )
                    }

                    val ambientTint = when (settings.ambientAccent) {
                        AmbientAccent.NONE -> Color.Transparent
                        AmbientAccent.PASTEL_SKY -> CatCalPalette.PastelSky.copy(alpha = if (isDark) 0.14f else 0.25f)
                        AmbientAccent.SAKURA_PINK -> CatCalPalette.PastelPink.copy(alpha = if (isDark) 0.14f else 0.28f)
                        AmbientAccent.LILAC_MIST -> CatCalPalette.PastelLilac.copy(alpha = if (isDark) 0.14f else 0.28f)
                        AmbientAccent.SEASONAL -> when (todaySeason) {
                            PersianSeason.SPRING -> CatCalPalette.PastelPink.copy(alpha = if (isDark) 0.12f else 0.22f)
                            PersianSeason.SUMMER -> CatCalPalette.PastelLime.copy(alpha = if (isDark) 0.10f else 0.20f)
                            PersianSeason.AUTUMN -> Color(0xFFFFB74D).copy(alpha = if (isDark) 0.11f else 0.18f)
                            PersianSeason.WINTER -> CatCalPalette.PastelSky.copy(alpha = if (isDark) 0.14f else 0.22f)
                        }
                    }

                    val bgBase = MaterialTheme.colorScheme.background

                    Box(modifier = Modifier.fillMaxSize()) {
                        // Layer captured by Kyant0/AndroidLiquidGlass for real-time lens refraction!
                        Box(
                            modifier = Modifier
                                .fillMaxSize()
                                .layerBackdrop(backdrop)
                                .background(bgBase)
                                .background(
                                    Brush.verticalGradient(
                                        colors = listOf(ambientTint, Color.Transparent, ambientTint.copy(alpha = ambientTint.alpha * 0.6f))
                                    )
                                )
                        ) {
                            if (settings.seasonalParticlesEnabled) {
                                SeasonalParticlesOverlay(
                                    season = todaySeason,
                                    isDark = isDark
                                )
                            }

                            Box(
                                modifier = Modifier
                                    .fillMaxSize()
                                    .statusBarsPadding()
                            ) {
                                when (selectedTab) {
                                    0 -> CalendarScreen(holidayRepo, settings.isPersian, isDark)
                                    1 -> TabrizMetroScreen(metroRepo, settings.isPersian, isDark)
                                    2 -> TasksScreen(settings, settings.isPersian, isDark)
                                    else -> HubAndSettingsScreen(settings, metroRepo, settings.isPersian, isDark)
                                }
                            }
                        }

                        // Floating Apple iOS 26 Liquid Glass Capsule Tab Bar
                        LiquidGlassFloatingTabBar(
                            tabs = tabs,
                            selectedIndex = selectedTab,
                            onSelect = { selectedTab = it },
                            backdrop = backdrop,
                            isDark = isDark,
                            isPersian = settings.isPersian,
                            modifier = Modifier
                                .align(Alignment.BottomCenter)
                                .navigationBarsPadding()
                        )
                    }
                }
            }
        }
    }
}
