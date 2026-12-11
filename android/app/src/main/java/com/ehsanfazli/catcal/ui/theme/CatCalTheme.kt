package com.ehsanfazli.catcal.ui.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import com.ehsanfazli.catcal.R
import com.ehsanfazli.catcal.data.AppearanceMode

val SfArabicFontFamily = FontFamily(
    Font(R.font.sf_arabic_light, FontWeight.Light),
    Font(R.font.sf_arabic_regular, FontWeight.Normal),
    Font(R.font.sf_arabic_medium, FontWeight.Medium),
    Font(R.font.sf_arabic_semibold, FontWeight.SemiBold),
    Font(R.font.sf_arabic_bold, FontWeight.Bold),
    Font(R.font.sf_arabic_heavy, FontWeight.ExtraBold),
    Font(R.font.sf_arabic_black, FontWeight.Black)
)

val SfArabicRoundedFamily = FontFamily(
    Font(R.font.sf_arabic_rounded_regular, FontWeight.Normal),
    Font(R.font.sf_arabic_semibold, FontWeight.SemiBold),
    Font(R.font.sf_arabic_bold, FontWeight.Bold),
    Font(R.font.sf_arabic_black, FontWeight.Black)
)

object CatCalPalette {
    val PastelSky = Color(0xFFB5DAFF)
    val PastelPink = Color(0xFFFFE2EC)
    val PastelLime = Color(0xFFE2F8B8)
    val PastelLilac = Color(0xFFF5ECFF)
    val PastelButter = Color(0xFFFFF5D6)

    val AppleBlue = Color(0xFF007AFF)
    val AppleBlueDark = Color(0xFF0A84FF)
    val HolidayRed = Color(0xFFFF3B30)
    val OccasionPurple = Color(0xFFAF52DE)
    val MetroGreen = Color(0xFF34C759)

    val LightBg = Color(0xFFF2F2F7)
    val LightSurface = Color(0xFFFFFFFF)
    val DarkBg = Color(0xFF000000)
    val DarkSurface = Color(0xFF1C1C1E)
}

private val LightColors = lightColorScheme(
    primary = CatCalPalette.AppleBlue,
    onPrimary = Color.White,
    secondary = CatCalPalette.OccasionPurple,
    background = CatCalPalette.LightBg,
    surface = CatCalPalette.LightSurface,
    surfaceVariant = Color(0xFFE5E5EA),
    onBackground = Color(0xFF111111),
    onSurface = Color(0xFF111111),
    onSurfaceVariant = Color(0xFF636366),
    error = CatCalPalette.HolidayRed
)

private val DarkColors = darkColorScheme(
    primary = CatCalPalette.AppleBlueDark,
    onPrimary = Color.White,
    secondary = Color(0xFFBF5AF2),
    background = CatCalPalette.DarkBg,
    surface = CatCalPalette.DarkSurface,
    surfaceVariant = Color(0xFF2C2C2E),
    onBackground = Color(0xFFF5F5F7),
    onSurface = Color(0xFFF5F5F7),
    onSurfaceVariant = Color(0xFFAEAEB2),
    error = Color(0xFFFF453A)
)

private val CatCalTypography = Typography(
    displaySmall = TextStyle(fontFamily = SfArabicFontFamily, fontWeight = FontWeight.Black, fontSize = 32.sp),
    headlineMedium = TextStyle(fontFamily = SfArabicFontFamily, fontWeight = FontWeight.Bold, fontSize = 24.sp),
    headlineSmall = TextStyle(fontFamily = SfArabicFontFamily, fontWeight = FontWeight.Bold, fontSize = 20.sp),
    titleLarge = TextStyle(fontFamily = SfArabicFontFamily, fontWeight = FontWeight.Bold, fontSize = 18.sp),
    titleMedium = TextStyle(fontFamily = SfArabicFontFamily, fontWeight = FontWeight.SemiBold, fontSize = 16.sp),
    bodyLarge = TextStyle(fontFamily = SfArabicFontFamily, fontWeight = FontWeight.Normal, fontSize = 15.sp),
    bodyMedium = TextStyle(fontFamily = SfArabicFontFamily, fontWeight = FontWeight.Normal, fontSize = 13.sp),
    labelLarge = TextStyle(fontFamily = SfArabicFontFamily, fontWeight = FontWeight.SemiBold, fontSize = 13.sp),
    labelMedium = TextStyle(fontFamily = SfArabicFontFamily, fontWeight = FontWeight.Medium, fontSize = 11.sp),
    labelSmall = TextStyle(fontFamily = SfArabicFontFamily, fontWeight = FontWeight.Medium, fontSize = 10.sp)
)

@Composable
fun CatCalTheme(
    appearanceMode: AppearanceMode,
    content: @Composable (isDark: Boolean) -> Unit
) {
    val isDark = when (appearanceMode) {
        AppearanceMode.SYSTEM -> isSystemInDarkTheme()
        AppearanceMode.LIGHT -> false
        AppearanceMode.DARK -> true
    }

    MaterialTheme(
        colorScheme = if (isDark) DarkColors else LightColors,
        typography = CatCalTypography
    ) {
        content(isDark)
    }
}
