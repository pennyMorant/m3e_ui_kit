package com.m3e.uikit.primitives

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.spring
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.ExperimentalMaterial3ExpressiveApi
import androidx.compose.material3.Icon
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.MaterialShapes
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.toShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.graphics.shapes.RoundedPolygon
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.shell.LocalM3ETabActivationTick

/**
 * 38x38 tonal icon badge (12dp radius, 9% tint), as the Flutter kit's `M3EIconBadge`.
 *
 * @param icon the icon, drawn at 22dp.
 * @param modifier the [Modifier] for the badge.
 * @param tint the icon's colour; the container is the same colour at 9%
 *   alpha.
 * @param contentDescription the icon's description for assistive tech, or
 *   `null` when it is decorative.
 */
@Composable
fun M3EIconBadge(
    icon: ImageVector,
    modifier: Modifier = Modifier,
    tint: Color = LocalContentColor.current,
    contentDescription: String? = null,
) {
    Box(
        modifier = modifier
            .size(38.dp)
            .background(
                color = tint.copy(alpha = 0.09f),
                shape = RoundedCornerShape(12.dp),
            ),
        contentAlignment = Alignment.Center,
    ) {
        Icon(
            imageVector = icon,
            contentDescription = contentDescription,
            tint = tint,
            modifier = Modifier.size(22.dp),
        )
    }
}

/**
 * Expressive icon badge in one of Material's own [MaterialShapes] (a 12-sided
 * cookie by default) that replays a gentle spring pop whenever its host tab
 * becomes active via [LocalM3ETabActivationTick].
 *
 * The pop starts from 86% scale and a 10° counter-clockwise tilt: the badge
 * springs back to full size first, then turns upright. It plays when the
 * tick changes, and when the badge appears in a tab whose tick is above 0.
 * Outside a tab stack, and in the tab shown first, the tick is 0 and the
 * badge holds still; under reduced motion too.
 *
 * @param icon the icon, drawn at 46% of [size].
 * @param modifier the [Modifier] for the badge.
 * @param size the badge's width and height.
 * @param containerColor the shape's fill.
 * @param contentColor the icon's colour.
 * @param shape the badge's outline, one of [MaterialShapes] or any other
 *   [RoundedPolygon].
 * @param contentDescription the icon's description for assistive tech, or
 *   `null` when it is decorative.
 */
@OptIn(ExperimentalMaterial3ExpressiveApi::class)
@Composable
fun M3EScallopedBadge(
    icon: ImageVector,
    modifier: Modifier = Modifier,
    size: Dp = 44.dp,
    containerColor: Color = MaterialTheme.colorScheme.primaryContainer,
    contentColor: Color = MaterialTheme.colorScheme.onPrimaryContainer,
    shape: RoundedPolygon = MaterialShapes.Cookie12Sided,
    contentDescription: String? = null,
) {
    val activationTick = LocalM3ETabActivationTick.current
    val reducedMotion = rememberReducedMotionEnabled()
    val scale = remember { Animatable(1f) }
    val rotation = remember { Animatable(0f) }

    LaunchedEffect(activationTick) {
        if (activationTick > 0 && !reducedMotion) {
            scale.snapTo(0.86f)
            rotation.snapTo(-10f)
            scale.animateTo(1f, spring(dampingRatio = 0.52f, stiffness = 360f))
            rotation.animateTo(0f, spring(dampingRatio = 0.65f, stiffness = 320f))
        }
    }

    Box(
        modifier = modifier
            .size(size)
            .graphicsLayer {
                scaleX = scale.value
                scaleY = scale.value
                rotationZ = rotation.value
            }
            .background(
                color = containerColor,
                shape = shape.toShape(),
            ),
        contentAlignment = Alignment.Center,
    ) {
        Icon(
            imageVector = icon,
            contentDescription = contentDescription,
            tint = contentColor,
            modifier = Modifier.size(size * 0.46f),
        )
    }
}
