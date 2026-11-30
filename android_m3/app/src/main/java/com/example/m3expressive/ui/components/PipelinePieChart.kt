package com.example.m3expressive.ui.components

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.unit.dp
import com.example.m3expressive.data.AppStrings
import com.example.m3expressive.data.Contact
import com.example.m3expressive.data.LocalAppLanguage
import com.example.m3expressive.data.tr
import com.example.m3expressive.theme.CardShape
import com.example.m3expressive.theme.PillShape
import kotlin.math.atan2

data class PieSlice(
    val stage: String,
    val count: Int,
    val color: Color,
    val sweepAngle: Float = 0f,
    val startAngle: Float = 0f
)

val PipelineStageColors = mapOf(
    "Target" to Color(0xFF2E6A45),      // M3 Primary Green
    "Share" to Color(0xFF0288D1),       // Vibrant Blue
    "Follow-Up" to Color(0xFFF57C00),   // Warm Amber
    "Convert" to Color(0xFF7B1FA2),     // Royal Purple
    "Repurchase" to Color(0xFF00796B)   // Deep Teal
)

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun PipelinePieChart(
    contacts: List<Contact>,
    selectedStage: String?,
    onSelectStage: (String?) -> Unit,
    modifier: Modifier = Modifier
) {
    val lang = LocalAppLanguage.current
    val total = contacts.size
    val stages = listOf("Target", "Share", "Follow-Up", "Convert", "Repurchase")

    // Calculate slice counts
    val counts = stages.map { st ->
        contacts.count { it.stage.equals(st, ignoreCase = true) }
    }

    val animationProgress = remember { Animatable(0f) }
    LaunchedEffect(contacts.size, selectedStage) {
        animationProgress.animateTo(
            targetValue = 1f,
            animationSpec = tween(durationMillis = 800)
        )
    }

    Card(
        shape = CardShape, // 20dp M3 Expressive card
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceContainerLow),
        modifier = modifier.fillMaxWidth()
    ) {
        Column(
            modifier = Modifier.padding(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = tr("funnel_chart_title"),
                    style = MaterialTheme.typography.titleMedium,
                    color = MaterialTheme.colorScheme.onSurface,
                    modifier = Modifier.weight(1f)
                )
                if (selectedStage != null) {
                    Text(
                        text = AppStrings.localizeStage(lang, selectedStage),
                        style = MaterialTheme.typography.labelMedium,
                        color = MaterialTheme.colorScheme.primary
                    )
                }
            }

            Spacer(modifier = Modifier.height(16.dp))

            // Chart area with Center Total
            Box(
                modifier = Modifier.size(200.dp),
                contentAlignment = Alignment.Center
            ) {
                if (total == 0) {
                    // Empty ring
                    Canvas(modifier = Modifier.size(180.dp)) {
                        drawCircle(
                            color = Color(0xFFDEE4DC),
                            style = Stroke(width = 24.dp.toPx(), cap = StrokeCap.Round)
                        )
                    }
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(
                            text = "0",
                            style = MaterialTheme.typography.headlineMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Text(
                            text = tr("no_leads"),
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                } else {
                    // Computed slices
                    var currentStart = -90f
                    val slices = mutableListOf<PieSlice>()
                    stages.forEachIndexed { index, st ->
                        val count = counts[index]
                        val sweep = if (total > 0) (count.toFloat() / total) * 360f else 0f
                        val color = PipelineStageColors[st] ?: MaterialTheme.colorScheme.primary
                        slices.add(
                            PieSlice(
                                stage = st,
                                count = count,
                                color = color,
                                sweepAngle = sweep,
                                startAngle = currentStart
                            )
                        )
                        currentStart += sweep
                    }

                    Canvas(
                        modifier = Modifier
                            .size(180.dp)
                            .pointerInput(slices, total) {
                                detectTapGestures { offset ->
                                    val center = Offset(size.width / 2f, size.height / 2f)
                                    val dx = offset.x - center.x
                                    val dy = offset.y - center.y
                                    var angle = Math.toDegrees(atan2(dy.toDouble(), dx.toDouble())).toFloat()
                                    if (angle < -90f) {
                                        angle += 360f
                                    }

                                    val tappedSlice = slices.find { slice ->
                                        if (slice.count == 0) false
                                        else angle >= slice.startAngle && angle <= (slice.startAngle + slice.sweepAngle)
                                    }

                                    if (tappedSlice != null) {
                                        if (selectedStage == tappedSlice.stage) {
                                            onSelectStage(null)
                                        } else {
                                            onSelectStage(tappedSlice.stage)
                                        }
                                    }
                                }
                            }
                    ) {
                        val strokeWidth = 26.dp.toPx()
                        val diameter = size.minDimension - strokeWidth
                        val topLeft = Offset((size.width - diameter) / 2f, (size.height - diameter) / 2f)
                        val arcSize = Size(diameter, diameter)

                        slices.forEach { slice ->
                            if (slice.count > 0) {
                                val isSelected = selectedStage == slice.stage || selectedStage == null
                                val sliceColor = if (isSelected) slice.color else slice.color.copy(alpha = 0.35f)
                                val actualSweep = slice.sweepAngle * animationProgress.value

                                drawArc(
                                    color = sliceColor,
                                    startAngle = slice.startAngle,
                                    sweepAngle = actualSweep,
                                    useCenter = false,
                                    topLeft = topLeft,
                                    size = arcSize,
                                    style = Stroke(width = strokeWidth)
                                )
                            }
                        }
                    }

                    // Center text overlay
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(
                            text = if (selectedStage != null) {
                                "${contacts.count { it.stage.equals(selectedStage, ignoreCase = true) }}"
                            } else {
                                "$total"
                            },
                            style = MaterialTheme.typography.headlineLarge,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Text(
                            text = if (selectedStage != null) AppStrings.localizeStage(lang, selectedStage) else tr("total_leads_count", total),
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
            }

            Spacer(modifier = Modifier.height(18.dp))

            // Interactive Legend Chips
            FlowRow(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.Center,
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                stages.forEachIndexed { index, st ->
                    val count = counts[index]
                    val pct = if (total > 0) (count * 100 / total) else 0
                    val isSelected = selectedStage == st
                    val color = PipelineStageColors[st] ?: MaterialTheme.colorScheme.primary

                    FilterChip(
                        selected = isSelected,
                        onClick = {
                            if (selectedStage == st) onSelectStage(null) else onSelectStage(st)
                        },
                        leadingIcon = {
                            Box(
                                modifier = Modifier
                                    .size(10.dp)
                                    .clip(CircleShape)
                                    .background(color)
                            )
                        },
                        label = {
                            Text(
                                text = "${AppStrings.localizeStage(lang, st)}: $count ($pct%)",
                                style = MaterialTheme.typography.labelSmall
                            )
                        },
                        shape = PillShape,
                        colors = FilterChipDefaults.filterChipColors(
                            selectedContainerColor = color.copy(alpha = 0.2f),
                            selectedLabelColor = MaterialTheme.colorScheme.onSurface
                        ),
                        modifier = Modifier.padding(horizontal = 4.dp)
                    )
                }
            }
        }
    }
}
