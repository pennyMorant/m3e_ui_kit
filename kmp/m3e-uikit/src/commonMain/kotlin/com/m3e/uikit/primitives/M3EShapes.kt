package com.m3e.uikit.primitives

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.spring
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Icon
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Outline
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.shell.LocalM3ETabActivationTick
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.sin

/**
 * M3 Expressive scalloped cookie shape (configurable petals and wave depth).
 */
class M3EScallopedShape(
    private val petals: Int = 8,
    private val amplitudeRatio: Float = 0.08f,
) : Shape {
    override fun createOutline(
        size: Size,
        layoutDirection: LayoutDirection,
        density: Density,
    ): Outline {
        val path = Path()
        val cx = size.width / 2f
        val cy = size.height / 2f
        val baseR = min(cx, cy) * (1f - amplitudeRatio)
        val amp = min(cx, cy) * amplitudeRatio
        val steps = petals * 12

        for (i in 0..steps) {
            val theta = (2.0 * PI * i / steps)
            val r = baseR + amp * cos(petals * theta).toFloat()
            val x = cx + r * cos(theta).toFloat()
            val y = cy + r * sin(theta).toFloat()
            if (i == 0) path.moveTo(x, y) else path.lineTo(x, y)
        }
        path.close()
        return Outline.Generic(path)
    }
}

/**
 * 4-lobe M3 Expressive clover shape.
 */
fun M3ECloverShape(): Shape = M3EScallopedShape(petals = 4, amplitudeRatio = 0.14f)

/**
 * 38x38 tonal icon badge matching Flutter's `AppIconBadge` (12dp radius, 9% tint).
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
 * Expressive scalloped icon badge that replays a gentle spring pop whenever
 * its host tab becomes active via [LocalM3ETabActivationTick].
 */
@Composable
fun M3EScallopedBadge(
    icon: ImageVector,
    modifier: Modifier = Modifier,
    size: Dp = 44.dp,
    containerColor: Color = MaterialTheme.colorScheme.primaryContainer,
    contentColor: Color = MaterialTheme.colorScheme.onPrimaryContainer,
    petals: Int = 8,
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
                shape = M3EScallopedShape(petals = petals),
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
