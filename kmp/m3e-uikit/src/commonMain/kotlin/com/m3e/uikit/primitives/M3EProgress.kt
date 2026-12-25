package com.m3e.uikit.primitives

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.ProgressIndicatorDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.State
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.rememberReducedMotionEnabled

/**
 * [progress] clamped to 0..1 and animated with Material's recommended spring.
 * The indicators read it in their draw phase, through their `progress`
 * lambda, so the animation redraws them without recomposing.
 */
@Composable
private fun animatedProgress(progress: Float, label: String): State<Float> {
    val reducedMotion = rememberReducedMotionEnabled()
    val target = if (progress.isNaN()) 0f else progress.coerceIn(0f, 1f)
    return animateFloatAsState(
        targetValue = target,
        animationSpec = if (reducedMotion) snap() else ProgressIndicatorDefaults.ProgressAnimationSpec,
        label = label,
    )
}

/**
 * Determinate linear progress: Material's own `LinearProgressIndicator`, in
 * its Expressive form (a gap between the active part and the track, and a stop
 * dot at the end of the track), drawn [height] thick.
 *
 * Changes in [progress] animate with
 * [ProgressIndicatorDefaults.ProgressAnimationSpec], or jump when the system
 * asks for reduced motion.
 *
 * @param progress the share done, from 0 to 1; values outside are clamped,
 *   and NaN counts as 0.
 * @param modifier the [Modifier] for the indicator, which fills the width it
 *   is given.
 * @param height the indicator's thickness.
 * @param gap the space between the active part and the track.
 * @param activeColor the colour of the part done.
 * @param trackColor the colour of the part left.
 */
@Composable
fun M3EGappedLinearProgress(
    progress: Float,
    modifier: Modifier = Modifier,
    height: Dp = 8.dp,
    gap: Dp = ProgressIndicatorDefaults.LinearIndicatorTrackGapSize,
    activeColor: Color = ProgressIndicatorDefaults.linearColor,
    trackColor: Color = ProgressIndicatorDefaults.linearTrackColor,
) {
    val animated = animatedProgress(progress, label = "gappedLinearProgress")
    LinearProgressIndicator(
        progress = { animated.value },
        modifier = modifier
            .fillMaxWidth()
            .height(height),
        color = activeColor,
        trackColor = trackColor,
        gapSize = gap,
    )
}

/**
 * Hero ring progress: Material's own determinate `CircularProgressIndicator`
 * at [size] with a [strokeWidth] stroke, and [centerContent] in the middle.
 *
 * Changes in [progress] animate with
 * [ProgressIndicatorDefaults.ProgressAnimationSpec], or jump when the system
 * asks for reduced motion.
 *
 * @param progress the share done, from 0 to 1; values outside are clamped,
 *   and NaN counts as 0.
 * @param modifier the [Modifier] for the ring.
 * @param size the ring's diameter.
 * @param strokeWidth the ring's thickness.
 * @param activeColor the colour of the arc done.
 * @param trackColor the colour of the arc left.
 * @param centerContent content in the middle of the ring, in a [BoxScope],
 *   centred.
 */
@Composable
fun M3EAnimatedRingProgress(
    progress: Float,
    modifier: Modifier = Modifier,
    size: Dp = 158.dp,
    strokeWidth: Dp = 26.dp,
    activeColor: Color = ProgressIndicatorDefaults.circularColor,
    trackColor: Color = ProgressIndicatorDefaults.circularDeterminateTrackColor,
    centerContent: @Composable BoxScope.() -> Unit = {},
) {
    val animated = animatedProgress(progress, label = "ringProgress")
    Box(
        modifier = modifier.size(size),
        contentAlignment = Alignment.Center,
    ) {
        CircularProgressIndicator(
            progress = { animated.value },
            modifier = Modifier.size(size),
            color = activeColor,
            strokeWidth = strokeWidth,
            trackColor = trackColor,
        )
        centerContent()
    }
}
