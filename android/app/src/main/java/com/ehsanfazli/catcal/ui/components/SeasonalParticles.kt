package com.ehsanfazli.catcal.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.rotate
import com.ehsanfazli.catcal.core.PersianSeason
import kotlin.math.sin
import kotlin.random.Random

private data class ParticleSeed(
    val xFrac: Float,
    val yOffset: Float,
    val speed: Float,
    val size: Float,
    val swayAmp: Float,
    val phase: Float,
    val rotSpeed: Float
)

@Composable
fun SeasonalParticlesOverlay(
    season: PersianSeason,
    isDark: Boolean,
    modifier: Modifier = Modifier
) {
    val seeds = remember(season) {
        val rnd = Random(season.ordinal * 997 + 42)
        List(20) {
            ParticleSeed(
                xFrac = rnd.nextFloat(),
                yOffset = rnd.nextFloat(),
                speed = 0.04f + rnd.nextFloat() * 0.045f,
                size = 7f + rnd.nextFloat() * 8f,
                swayAmp = 14f + rnd.nextFloat() * 20f,
                phase = rnd.nextFloat() * 6.28f,
                rotSpeed = (rnd.nextFloat() - 0.5f) * 45f
            )
        }
    }

    var timeSec by remember { mutableLongStateOf(0L) }
    LaunchedEffect(Unit) {
        val start = withFrameNanos { it }
        while (true) {
            withFrameNanos { now ->
                timeSec = (now - start) / 16_000_000L
            }
        }
    }

    val color = when (season) {
        PersianSeason.SPRING -> if (isDark) Color(0x55FFB5D0) else Color(0x66FF85B3)
        PersianSeason.SUMMER -> if (isDark) Color(0x445CE08C) else Color(0x5534C759)
        PersianSeason.AUTUMN -> if (isDark) Color(0x55FF9F43) else Color(0x66E67E22)
        PersianSeason.WINTER -> if (isDark) Color(0x66FFFFFF) else Color(0x7790CAF9)
    }

    Canvas(modifier = modifier.fillMaxSize()) {
        val t = timeSec * 0.016f
        for (p in seeds) {
            val yFrac = (p.yOffset + t * p.speed) % 1.0f
            val x = p.xFrac * size.width + sin(t * 1.4f + p.phase) * p.swayAmp
            val y = yFrac * size.height
            val angle = t * p.rotSpeed
            rotate(degrees = angle, pivot = Offset(x, y)) {
                if (season == PersianSeason.WINTER) {
                    drawCircle(color = color, radius = p.size * 0.48f, center = Offset(x, y))
                } else {
                    drawOval(
                        color = color,
                        topLeft = Offset(x - p.size * 0.6f, y - p.size * 0.35f),
                        size = Size(p.size * 1.2f, p.size * 0.7f)
                    )
                }
            }
        }
    }
}
