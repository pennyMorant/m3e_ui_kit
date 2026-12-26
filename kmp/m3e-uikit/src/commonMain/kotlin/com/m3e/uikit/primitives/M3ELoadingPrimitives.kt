package com.m3e.uikit.primitives

import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.progressSemantics
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Shield
import androidx.compose.material3.ExperimentalMaterial3ExpressiveApi
import androidx.compose.material3.Icon
import androidx.compose.material3.LoadingIndicator
import androidx.compose.material3.LoadingIndicatorDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.runtime.Composable
import androidx.compose.runtime.State
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.shell.LocalM3ETabActive
import com.m3e.uikit.theme.M3ERadius

/**
 * The skeleton's pulsing alpha. Read it only where it is drawn (in a
 * `graphicsLayer` block), so the pulse redraws a layer without recomposing.
 */
@Composable
private fun rememberPulseAlpha(): State<Float> {
    val reducedMotion = rememberReducedMotionEnabled()
    // Static under reduced motion, and in a tab that is not showing.
    if (reducedMotion || !LocalM3ETabActive.current) return StillPulseAlpha
    val transition = rememberInfiniteTransition(label = "m3ePulse")
    return transition.animateFloat(
        initialValue = 0.55f,
        targetValue = 1.0f,
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = 1200, easing = FastOutSlowInEasing),
            repeatMode = RepeatMode.Reverse,
        ),
        label = "pulseAlpha",
    )
}

private object StillPulseAlpha : State<Float> {
    override val value: Float = 0.85f
}

/**
 * Pulsing tonal placeholder block for card-level skeleton loading states.
 *
 * A `surfaceContainerHigh` block whose alpha pulses between 55% and 100%,
 * 1.2 seconds each way. It holds still at 85% under reduced motion, and in a
 * tab of [M3ESpringSlideTabStack][com.m3e.uikit.shell.M3ESpringSlideTabStack]
 * that is not showing ([LocalM3ETabActive][com.m3e.uikit.shell.LocalM3ETabActive]).
 *
 * @param height the block's height.
 * @param modifier the [Modifier] for the block; give it a width, for example
 *   with `fillMaxWidth()`.
 * @param shape the block's shape; the kit's `tileShape` by default.
 */
@Composable
fun M3EPulseBox(
    height: Dp,
    modifier: Modifier = Modifier,
    shape: Shape = M3ERadius.tileShape,
) {
    val cs = MaterialTheme.colorScheme
    val alpha = rememberPulseAlpha()
    Box(
        modifier = modifier
            .height(height)
            .graphicsLayer { this.alpha = alpha.value }
            .background(color = cs.surfaceContainerHigh, shape = shape),
    )
}

/**
 * Full-page M3E pulse skeleton: a hero card, a row of two metric tiles and two
 * list items.
 *
 * Built from [M3EPulseBox]es, so it pulses, and holds still, as they do.
 * To assistive tech the boxes are one indeterminate progress indicator,
 * which says it is in progress, as Material's own.
 *
 * @param modifier the [Modifier] for the skeleton, which fills the size it is
 *   given.
 */
@Composable
fun M3EPageSkeleton(
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier
            .fillMaxSize()
            .progressSemantics()
            .padding(horizontal = 16.dp, vertical = 12.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        M3EPulseBox(
            height = 148.dp,
            modifier = Modifier.fillMaxWidth(),
            shape = M3ERadius.cardShape,
        )
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            M3EPulseBox(
                height = 92.dp,
                modifier = Modifier.weight(1f),
                shape = M3ERadius.cardShape,
            )
            M3EPulseBox(
                height = 92.dp,
                modifier = Modifier.weight(1f),
                shape = M3ERadius.cardShape,
            )
        }
        M3EPulseBox(
            height = 68.dp,
            modifier = Modifier.fillMaxWidth(),
            shape = M3ERadius.tileShape,
        )
        M3EPulseBox(
            height = 68.dp,
            modifier = Modifier.fillMaxWidth(),
            shape = M3ERadius.tileShape,
        )
    }
}

/**
 * Branded M3 Expressive loading screen for a cold start or any app-wide
 * wait: [icon], the app's own (a shield by default), over Material's
 * `LoadingIndicator`.
 *
 * The icon sits in a 68dp `primaryContainer` square with 24dp corners that
 * pulses as [M3EPulseBox] does. In a tab that is not showing, the pulse
 * holds still and an empty space of the same size takes the loading
 * indicator's place.
 *
 * @param modifier the [Modifier] for the screen, which fills the size it is
 *   given with `surface`.
 * @param icon the icon in the badge; decorative.
 */
@OptIn(ExperimentalMaterial3ExpressiveApi::class)
@Composable
fun M3EAppLoadingScreen(
    modifier: Modifier = Modifier,
    icon: ImageVector = Icons.Rounded.Shield,
) {
    val cs = MaterialTheme.colorScheme
    val pulseAlpha = rememberPulseAlpha()

    Surface(
        modifier = modifier.fillMaxSize(),
        color = cs.surface,
    ) {
        Box(
            modifier = Modifier.fillMaxSize(),
            contentAlignment = Alignment.Center,
        ) {
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                Box(
                    modifier = Modifier
                        .size(68.dp)
                        .graphicsLayer { alpha = pulseAlpha.value }
                        .background(
                            color = cs.primaryContainer,
                            shape = RoundedCornerShape(24.dp),
                        ),
                    contentAlignment = Alignment.Center,
                ) {
                    Icon(
                        imageVector = icon,
                        contentDescription = null,
                        tint = cs.onPrimaryContainer,
                        modifier = Modifier.size(32.dp),
                    )
                }
                Spacer(Modifier.height(16.dp))
                if (LocalM3ETabActive.current) {
                    LoadingIndicator(color = cs.primary)
                } else {
                    // Same size, without the animation, in a hidden tab.
                    Spacer(
                        Modifier.size(
                            LoadingIndicatorDefaults.ContainerWidth,
                            LoadingIndicatorDefaults.ContainerHeight,
                        ),
                    )
                }
            }
        }
    }
}
