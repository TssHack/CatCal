package com.ehsanfazli.catcal.ui.components

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.size
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.graphics.drawscope.scale
import androidx.compose.ui.graphics.drawscope.translate
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.ehsanfazli.catcal.ui.theme.CatCalPalette
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

@Composable
fun CatBlobMascot(
    modifier: Modifier = Modifier,
    size: Dp = 76.dp,
    bodyColor: Color = CatCalPalette.PastelSky,
    showPinkBow: Boolean = true,
    onBoop: (() -> Unit)? = null
) {
    val infinite = rememberInfiniteTransition(label = "cat_breathe")
    val breathe by infinite.animateFloat(
        initialValue = 0.985f,
        targetValue = 1.025f,
        animationSpec = infiniteRepeatable(
            animation = tween(1800),
            repeatMode = RepeatMode.Reverse
        ),
        label = "breathe"
    )

    var isBlinking by remember { mutableIntStateOf(0) }
    LaunchedEffect(Unit) {
        while (true) {
            delay(3600)
            isBlinking = 1
            delay(140)
            isBlinking = 0
        }
    }

    val boopScale = remember { Animatable(1f) }
    var heartBurst by remember { mutableIntStateOf(0) }
    val scope = rememberCoroutineScope()

    Box(
        modifier = modifier
            .size(size)
            .clickable(
                interactionSource = remember { MutableInteractionSource() },
                indication = null
            ) {
                scope.launch {
                    heartBurst++
                    boopScale.animateTo(1.16f, spring(stiffness = Spring.StiffnessHigh))
                    boopScale.animateTo(1f, spring(dampingRatio = Spring.DampingRatioMediumBouncy))
                }
                onBoop?.invoke()
            },
        contentAlignment = Alignment.Center
    ) {
        Canvas(
            modifier = Modifier
                .size(size)
                .graphicsLayer {
                    val s = breathe * boopScale.value
                    scaleX = s
                    scaleY = s
                }
        ) {
            val s = minOf(this.size.width, this.size.height) / 300f
            translate(left = this.size.width / 2f, top = this.size.height * 0.56f) {
                scale(scaleX = s, scaleY = s, pivot = Offset.Zero) {
                    val body = Path().apply {
                        moveTo(-68f, -96f)
                        lineTo(-58f, -144f)
                        lineTo(-18f, -114f)
                        quadraticTo(4f, -119f, 26f, -113f)
                        lineTo(62f, -146f)
                        lineTo(72f, -92f)
                        cubicTo(88f, -58f, 96f, 6f, 98f, 76f)
                        cubicTo(98f, 94f, 86f, 102f, 76f, 92f)
                        cubicTo(68f, 103f, 56f, 103f, 49f, 92f)
                        cubicTo(41f, 101f, 30f, 98f, 28f, 84f)
                        lineTo(-32f, 84f)
                        cubicTo(-34f, 98f, -45f, 101f, -53f, 92f)
                        cubicTo(-60f, 103f, -72f, 103f, -80f, 92f)
                        cubicTo(-90f, 102f, -102f, 94f, -100f, 76f)
                        cubicTo(-96f, 6f, -86f, -56f, -68f, -96f)
                        close()
                    }
                    drawPath(body, color = bodyColor)
                    drawPath(
                        body,
                        color = Color.Black,
                        style = Stroke(width = 11f, cap = StrokeCap.Round, join = StrokeJoin.Round)
                    )

                    // Blush
                    val blush = Color(0x73FF8FB0)
                    drawOval(blush, topLeft = Offset(-64f, -44f), size = Size(38f, 22f))
                    drawOval(blush, topLeft = Offset(28f, -44f), size = Size(38f, 22f))

                    // Eyes
                    if (isBlinking == 1) {
                        drawLine(Color.Black, Offset(-42f, -55f), Offset(-26f, -55f), strokeWidth = 7f, cap = StrokeCap.Round)
                        drawLine(Color.Black, Offset(26f, -55f), Offset(42f, -55f), strokeWidth = 7f, cap = StrokeCap.Round)
                    } else {
                        drawOval(Color.Black, topLeft = Offset(-40f, -62f), size = Size(13f, 13f))
                        drawOval(Color.Black, topLeft = Offset(28f, -62f), size = Size(13f, 13f))
                    }

                    // ":3" Mouth
                    val mouth = Path().apply {
                        moveTo(-12f, -48f)
                        quadraticTo(-6f, -40f, 0f, -48f)
                        quadraticTo(6f, -40f, 12f, -48f)
                    }
                    drawPath(mouth, color = Color.Black, style = Stroke(width = 8f, cap = StrokeCap.Round))

                    // Pink Bow
                    if (showPinkBow) {
                        translate(left = 54f, top = -110f) {
                            rotate(degrees = 22f, pivot = Offset.Zero) {
                                val bow = Color(0xFFFFB5D0)
                                drawOval(bow, topLeft = Offset(-32f, -15f), size = Size(32f, 22f))
                                drawOval(bow, topLeft = Offset(0f, -15f), size = Size(32f, 22f))
                                drawOval(Color(0xFFFFA3C4), topLeft = Offset(-8f, -10f), size = Size(16f, 16f))
                            }
                        }
                    }
                }
            }
        }

        if (heartBurst > 0) {
            Text(
                text = if (heartBurst % 2 == 0) "💖" else "✨",
                fontSize = 14.sp,
                modifier = Modifier
                    .align(Alignment.TopEnd)
                    .offset(x = 2.dp, y = (-4).dp)
            )
        }
    }
}
