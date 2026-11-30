package com.example.m3expressive.ui.components

import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.m3expressive.data.tr
import com.example.m3expressive.theme.OnPrimaryContainer
import com.example.m3expressive.theme.Primary
import com.example.m3expressive.theme.SurfaceContainerLowest
import com.example.m3expressive.theme.WarmthCold
import com.example.m3expressive.theme.WarmthHot
import com.example.m3expressive.theme.WarmthWarm
import java.util.Locale

@Composable
fun PvConsistencyGauge(
    currentPv: Double,
    targetPv: Double = 100.0,
    modifier: Modifier = Modifier
) {
    val progressRatio = (currentPv / targetPv).coerceIn(0.0, 1.0).toFloat()
    val animatedProgress by animateFloatAsState(
        targetValue = progressRatio,
        animationSpec = tween(durationMillis = 1000, easing = FastOutSlowInEasing),
        label = "pvProgressAnim"
    )

    Box(
        modifier = modifier.size(110.dp),
        contentAlignment = Alignment.Center
    ) {
        Canvas(modifier = Modifier.size(100.dp)) {
            val strokeWidth = 8.dp.toPx()
            val arcSize = size.width - strokeWidth
            val topLeft = Offset(strokeWidth / 2f, strokeWidth / 2f)

            drawArc(
                color = Color(0xFFE2E8F0),
                startAngle = 150f,
                sweepAngle = 240f,
                useCenter = false,
                topLeft = topLeft,
                size = Size(arcSize, arcSize),
                style = Stroke(width = strokeWidth, cap = StrokeCap.Round)
            )

            val activeSweep = 240f * animatedProgress
            if (activeSweep > 0f) {
                drawArc(
                    color = if (animatedProgress >= 1f) Color(0xFF10B981) else OnPrimaryContainer,
                    startAngle = 150f,
                    sweepAngle = activeSweep,
                    useCenter = false,
                    topLeft = topLeft,
                    size = Size(arcSize, arcSize),
                    style = Stroke(width = strokeWidth, cap = StrokeCap.Round)
                )
            }
        }

        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center
        ) {
            Text(
                text = String.format(Locale.getDefault(), "%.1f", currentPv),
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold,
                color = Color.White,
                fontSize = 17.sp,
                maxLines = 1
            )
            Text(
                text = "/ ${targetPv.toInt()} PV",
                style = MaterialTheme.typography.labelSmall,
                color = OnPrimaryContainer,
                fontSize = 10.sp,
                maxLines = 1
            )
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun MarginRoiBreakdownCard(
    dpTotal: Double,
    retailProfit: Double,
    bvTotal: Double,
    modifier: Modifier = Modifier
) {
    val roiPercent = if (dpTotal > 0) ((retailProfit / dpTotal) * 100.0) else 0.0

    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(12.dp),
        color = Color(0xFF1E4B31)
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = tr("order_roi_breakdown"),
                    style = MaterialTheme.typography.labelSmall,
                    fontWeight = FontWeight.Bold,
                    color = OnPrimaryContainer,
                    letterSpacing = 0.5.sp,
                    modifier = Modifier.weight(1f),
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
                Spacer(modifier = Modifier.width(6.dp))
                Surface(
                    shape = RoundedCornerShape(12.dp),
                    color = Color(0xFF10B981).copy(alpha = 0.25f)
                ) {
                    Text(
                        text = tr("roi_margin_badge", String.format(Locale.getDefault(), "%.1f", roiPercent)),
                        style = MaterialTheme.typography.labelSmall,
                        fontWeight = FontWeight.Bold,
                        color = Color(0xFFA7F3D0),
                        maxLines = 1,
                        modifier = Modifier.padding(horizontal = 8.dp, vertical = 2.dp)
                    )
                }
            }

            val totalValue = dpTotal + retailProfit
            val dpRatio = if (totalValue > 0) (dpTotal / totalValue).toFloat().coerceIn(0.1f, 0.9f) else 0.8f
            val profitRatio = (1f - dpRatio).coerceIn(0.1f, 0.9f)

            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(8.dp)
                    .clip(RoundedCornerShape(4.dp))
            ) {
                Box(
                    modifier = Modifier
                        .weight(dpRatio)
                        .fillMaxHeight()
                        .background(Color(0xFF6EE7B7))
                )
                Spacer(modifier = Modifier.width(2.dp))
                Box(
                    modifier = Modifier
                        .weight(profitRatio)
                        .fillMaxHeight()
                        .background(Color(0xFFFCD34D))
                )
            }

            FlowRow(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalArrangement = Arrangement.spacedBy(4.dp)
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(modifier = Modifier.size(7.dp).clip(CircleShape).background(Color(0xFF6EE7B7)))
                    Spacer(modifier = Modifier.width(4.dp))
                    Text(
                        text = tr("cost_label", dpTotal.toInt()),
                        style = MaterialTheme.typography.labelSmall,
                        color = Color(0xFFD1FAE5),
                        maxLines = 1
                    )
                }
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(modifier = Modifier.size(7.dp).clip(CircleShape).background(Color(0xFFFCD34D)))
                    Spacer(modifier = Modifier.width(4.dp))
                    Text(
                        text = tr("profit_label", retailProfit.toInt()),
                        style = MaterialTheme.typography.labelSmall,
                        fontWeight = FontWeight.Bold,
                        color = Color(0xFFFEF3C7),
                        maxLines = 1
                    )
                }
                Text(
                    text = "${bvTotal.toInt()} BV",
                    style = MaterialTheme.typography.labelSmall,
                    color = OnPrimaryContainer,
                    maxLines = 1
                )
            }
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun PipelineWarmthDistributionBar(
    hotCount: Int,
    warmCount: Int,
    coldCount: Int,
    modifier: Modifier = Modifier
) {
    val total = (hotCount + warmCount + coldCount).coerceAtLeast(1)
    val hotWeight = (hotCount.toFloat() / total).coerceAtLeast(0.05f)
    val warmWeight = (warmCount.toFloat() / total).coerceAtLeast(0.05f)
    val coldWeight = (coldCount.toFloat() / total).coerceAtLeast(0.05f)

    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(12.dp),
        color = SurfaceContainerLowest,
        shadowElevation = 0.5.dp
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 14.dp, vertical = 10.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = tr("pipeline_health"),
                    style = MaterialTheme.typography.labelSmall,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    letterSpacing = 0.5.sp,
                    modifier = Modifier.weight(1f),
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
                Spacer(modifier = Modifier.width(6.dp))
                Text(
                    text = tr("total_leads_count", hotCount + warmCount + coldCount),
                    style = MaterialTheme.typography.labelSmall,
                    fontWeight = FontWeight.SemiBold,
                    color = Primary,
                    maxLines = 1
                )
            }

            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(6.dp)
                    .clip(RoundedCornerShape(3.dp))
            ) {
                Box(
                    modifier = Modifier
                        .weight(hotWeight)
                        .fillMaxHeight()
                        .background(WarmthHot)
                )
                Spacer(modifier = Modifier.width(2.dp))
                Box(
                    modifier = Modifier
                        .weight(warmWeight)
                        .fillMaxHeight()
                        .background(WarmthWarm)
                )
                Spacer(modifier = Modifier.width(2.dp))
                Box(
                    modifier = Modifier
                        .weight(coldWeight)
                        .fillMaxHeight()
                        .background(WarmthCold)
                )
            }

            FlowRow(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(14.dp),
                verticalArrangement = Arrangement.spacedBy(6.dp)
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(modifier = Modifier.size(6.dp).clip(CircleShape).background(WarmthHot))
                    Spacer(modifier = Modifier.width(4.dp))
                    Text(
                        text = "${tr("warmth_hot")} ($hotCount)",
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.onSurface,
                        maxLines = 1
                    )
                }
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(modifier = Modifier.size(6.dp).clip(CircleShape).background(WarmthWarm))
                    Spacer(modifier = Modifier.width(4.dp))
                    Text(
                        text = "${tr("warmth_warm")} ($warmCount)",
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.onSurface,
                        maxLines = 1
                    )
                }
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(modifier = Modifier.size(6.dp).clip(CircleShape).background(WarmthCold))
                    Spacer(modifier = Modifier.width(4.dp))
                    Text(
                        text = "${tr("warmth_cold")} ($coldCount)",
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.onSurface,
                        maxLines = 1
                    )
                }
            }
        }
    }
}
