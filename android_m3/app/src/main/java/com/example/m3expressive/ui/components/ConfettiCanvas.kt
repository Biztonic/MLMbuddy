package com.example.m3expressive.ui.components

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.graphics.drawscope.withTransform
import com.example.m3expressive.theme.OnPrimaryContainer
import com.example.m3expressive.theme.Primary
import kotlin.math.cos
import kotlin.math.sin
import kotlin.random.Random

private data class ConfettiParticle(
    val initialXRatio: Float,
    val initialYRatio: Float,
    val velocityX: Float,
    val velocityY: Float,
    val size: Float,
    val aspectRatio: Float,
    val color: Color,
    val initialRotation: Float,
    val rotationSpeed: Float,
    val isCircle: Boolean
)

/**
 * 60fps Hardware-Accelerated Particle Confetti Celebration Overlay.
 * Triggers on milestone achievements (such as crossing 100 PV in the Consistency Basket).
 */
@Composable
fun ConfettiCelebrationOverlay(
    trigger: Boolean,
    onAnimationEnd: () -> Unit = {},
    modifier: Modifier = Modifier
) {
    if (!trigger) return

    val progress = remember { Animatable(0f) }

    val palette = remember {
        listOf(
            Primary,
            OnPrimaryContainer,
            Color(0xFFF59E0B), // Warm Gold
            Color(0xFFE11D48), // Ruby Coral
            Color(0xFF2563EB), // Sapphire
            Color(0xFF10B981)  // Emerald
        )
    }

    val particles = remember {
        val rand = Random(42)
        List(60) {
            val angle = rand.nextDouble(-Math.PI * 0.9, -Math.PI * 0.1).toFloat()
            val speed = rand.nextFloat() * 700f + 500f
            ConfettiParticle(
                initialXRatio = rand.nextFloat() * 0.4f + 0.3f, // Cluster around center
                initialYRatio = 0.5f,
                velocityX = cos(angle) * speed,
                velocityY = sin(angle) * speed,
                size = rand.nextFloat() * 10f + 8f,
                aspectRatio = if (rand.nextBoolean()) 2.5f else 1.0f,
                color = palette[rand.nextInt(palette.size)],
                initialRotation = rand.nextFloat() * 360f,
                rotationSpeed = (rand.nextFloat() - 0.5f) * 720f,
                isCircle = rand.nextFloat() < 0.25f
            )
        }
    }

    LaunchedEffect(trigger) {
        progress.snapTo(0f)
        progress.animateTo(
            targetValue = 1f,
            animationSpec = tween(durationMillis = 2400, easing = LinearEasing)
        )
        onAnimationEnd()
    }

    val t = progress.value
    if (t in 0.001f..0.999f) {
        Canvas(modifier = modifier.fillMaxSize()) {
            val canvasWidth = size.width
            val canvasHeight = size.height
            val gravity = 1400f

            val alpha = if (t > 0.75f) {
                ((1f - t) / 0.25f).coerceIn(0f, 1f)
            } else {
                1f
            }

            particles.forEach { p ->
                val x = (p.initialXRatio * canvasWidth) + (p.velocityX * t) + (sin(t * 8f + p.initialRotation) * 30f)
                val y = (p.initialYRatio * canvasHeight) + (p.velocityY * t) + (0.5f * gravity * t * t)
                val currentRot = p.initialRotation + (p.rotationSpeed * t)

                if (x in -50f..(canvasWidth + 50f) && y in -50f..(canvasHeight + 50f)) {
                    val pColor = p.color.copy(alpha = alpha)

                    if (p.isCircle) {
                        drawCircle(
                            color = pColor,
                            radius = p.size / 2f,
                            center = Offset(x, y)
                        )
                    } else {
                        rotate(degrees = currentRot, pivot = Offset(x, y)) {
                            drawRect(
                                color = pColor,
                                topLeft = Offset(x - (p.size * p.aspectRatio) / 2f, y - p.size / 2f),
                                size = Size(p.size * p.aspectRatio, p.size)
                            )
                        }
                    }
                }
            }
        }
    }
}
