package com.m3e.uikit.primitives

import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.rememberReducedMotionEnabled

private val ProgressEasing = CubicBezierEasing(0.33f, 1f, 0.68f, 1f)

/**
 * M3 Expressive gapped linear progress bar with pill caps and a crisp gap
 * between active fill and remaining track.
 */
@Composable
fun M3EGappedLinearProgress(
    progress: Float,
    modifier: Modifier = Modifier,
    height: Dp = 8.dp,
    gap: Dp = 5.dp,
    activeColor: Color = MaterialTheme.colorScheme.primary,
    trackColor: Color = MaterialTheme.colorScheme.surfaceContainerHighest,
) {
    val reducedMotion = rememberReducedMotionEnabled()
    val clamped = progress.coerceIn(0f, 1f)
    val animatedProgress by animateFloatAsState(
        targetValue = clamped,
        animationSpec = tween(if (reducedMotion) 0 else 420, easing = ProgressEasing),
        label = "gappedLinearProgress",
    )

    Canvas(
        modifier = modifier
            .fillMaxWidth()
            .height(height),
    ) {
        val h = size.height
        val radius = CornerRadius(h / 2f, h / 2f)
        val gapPx = gap.toPx()
        val activeW = size.width * animatedProgress

        if (activeW > 0f) {
            drawRoundRect(
                color = activeColor,
                topLeft = Offset.Zero,
                size = Size(activeW.coerceAtLeast(h.coerceAtMost(size.width)), h),
                cornerRadius = radius,
            )
        }

        val trackStart = if (activeW > 0f) (activeW + gapPx) else 0f
        val trackW = size.width - trackStart
        if (trackW > 1f) {
            drawRoundRect(
                color = trackColor,
                topLeft = Offset(trackStart, 0f),
                size = Size(trackW, h),
                cornerRadius = radius,
            )
        }
    }
}

/**
 * Hero radial ring progress matching Dashboard Budget & Tax Compliance Hero rings.
 * Sweeps smoothly over 520ms `EaseOutCubic` on mount and updates.
 */
@Composable
fun M3EAnimatedRingProgress(
    progress: Float,
    modifier: Modifier = Modifier,
    size: Dp = 158.dp,
    strokeWidth: Dp = 26.dp,
    activeColor: Color = MaterialTheme.colorScheme.primary,
    trackColor: Color = MaterialTheme.colorScheme.surfaceContainerHighest,
    centerContent: @Composable BoxScope.() -> Unit = {},
) {
    val reducedMotion = rememberReducedMotionEnabled()
    val animatedProgress by animateFloatAsState(
        targetValue = progress.coerceIn(0f, 1f),
        animationSpec = tween(if (reducedMotion) 0 else 520, easing = ProgressEasing),
        label = "ringProgress",
    )

    Box(
        modifier = modifier.size(size),
        contentAlignment = Alignment.Center,
    ) {
        Canvas(modifier = Modifier.matchParentSize()) {
            val strokePx = strokeWidth.toPx()
            val inset = strokePx / 2f
            val arcSize = Size(this.size.width - strokePx, this.size.height - strokePx)
            val topLeft = Offset(inset, inset)

            drawArc(
                color = trackColor,
                startAngle = 0f,
                sweepAngle = 360f,
                useCenter = false,
                topLeft = topLeft,
                size = arcSize,
                style = Stroke(width = strokePx, cap = StrokeCap.Round),
            )
            if (animatedProgress > 0.001f) {
                drawArc(
                    color = activeColor,
                    startAngle = -90f,
                    sweepAngle = 360f * animatedProgress,
                    useCenter = false,
                    topLeft = topLeft,
                    size = arcSize,
                    style = Stroke(width = strokePx, cap = StrokeCap.Round),
                )
            }
        }
        centerContent()
    }
}
