package com.m3e.uikit.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FloatingActionButtonDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.PlainTooltip
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TooltipAnchorPosition
import androidx.compose.material3.TooltipBox
import androidx.compose.material3.TooltipDefaults
import androidx.compose.material3.contentColorFor
import androidx.compose.material3.rememberTooltipState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.snapshotFlow
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.disabled
import androidx.compose.ui.semantics.onClick
import androidx.compose.ui.semantics.onLongClick
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.M3EHapticsConfig
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.theme.M3EMotion
import com.m3e.uikit.theme.m3eMotionSpec
import kotlinx.coroutines.launch

/** The scale the FAB pops from, and shrinks to while pressed. */
private const val POP_SCALE = 0.93f

/**
 * Shadowless large circular M3 Expressive `+` FAB, with an overshooting pop
 * when it opens or closes, and a light haptic on click.
 *
 * Built on Material's `Surface`, as Compose's `FloatingActionButton` is
 * (which has no disabled state), with `FloatingActionButtonDefaults`'
 * colours and no elevation. Closed, it is [containerColor] with a
 * [contentColor] [icon]; open ([expanded]), it turns `primary` with an
 * `onPrimary` icon turned 45 degrees (a `+` becomes an `×`). Disabled, it
 * is Material's disabled FAB (Material Components' M3 FAB colours, as
 * Compose's FAB has no disabled state): an `onSurface` 12% container with
 * an `onSurface` 38% icon, as a disabled button's. The colours
 * change with the theme's default effects spring and the icon turns with
 * its fast spatial spring (`MaterialTheme.motionScheme`); each change of
 * [expanded] plays a pop from 93% scale, and pressed the FAB shrinks to
 * 93%, both with the fast spatial spring, which overshoots in the
 * expressive scheme. Under reduced motion it changes at once, without the
 * pop. Its press
 * ripple is its content colour, as a FAB's.
 *
 * To assistive tech it is a button named by its [tooltip], as Compose's
 * FABs leave their name to the caller; a long press shows the tooltip
 * (Material's plain tooltip, above the FAB), with the long-press haptic
 * when the kit's haptics are on.
 *
 * @param onClick called when the FAB is clicked, after a light-impact
 *   haptic.
 * @param modifier the [Modifier] for the FAB.
 * @param enabled whether the FAB takes clicks; when false it is drawn in
 *   the disabled colours and assistive tech hears that it is disabled.
 * @param expanded whether what the FAB opens is open.
 * @param icon the icon, drawn at 28dp.
 * @param tooltip the tooltip a long press shows, which also names the FAB
 *   for assistive tech; no tooltip and no name when `null` or empty.
 * @param size the FAB's diameter.
 * @param containerColor the fill while closed; it blends into `primary` as
 *   the FAB opens.
 * @param contentColor the icon's colour while closed; it blends into
 *   `onPrimary` as the FAB opens.
 */
@Composable
fun M3EAddFab(
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    expanded: Boolean = false,
    icon: ImageVector = Icons.Rounded.Add,
    tooltip: String? = null,
    size: Dp = 64.dp,
    containerColor: Color = FloatingActionButtonDefaults.containerColor,
    contentColor: Color = contentColorFor(containerColor),
) {
    val cs = MaterialTheme.colorScheme
    val haptics = rememberM3EHaptics()
    val reducedMotion = rememberReducedMotionEnabled()
    val interactionSource = remember { MutableInteractionSource() }
    val pressed by interactionSource.collectIsPressedAsState()
    val colorSpec = m3eMotionSpec<Color>(M3EMotion.DefaultEffects, reducedMotion)
    val spatialSpec = m3eMotionSpec<Float>(M3EMotion.FastSpatial, reducedMotion)

    // Colours blend in Oklab, as Compose's animateColorAsState does.
    val bg by animateColorAsState(
        targetValue = when {
            !enabled -> cs.onSurface.copy(alpha = 0.12f)
            expanded -> cs.primary
            else -> containerColor
        },
        animationSpec = colorSpec,
        label = "addFabContainer",
    )
    val fg by animateColorAsState(
        targetValue = when {
            !enabled -> disabledContentColor(cs)
            expanded -> cs.onPrimary
            else -> contentColor
        },
        animationSpec = colorSpec,
        label = "addFabContent",
    )
    val turn by animateFloatAsState(
        targetValue = if (expanded) 45f else 0f,
        animationSpec = spatialSpec,
        label = "addFabTurn",
    )

    // 93% while pressed, else 100%; and a pop from 93% on each change of
    // `expanded`, not on the first composition, and never under reduced
    // motion. Each animation takes over from the one before, with its speed.
    val scale = remember { Animatable(1f) }
    val held = pressed && enabled
    val lastExpanded = remember { booleanArrayOf(expanded) }
    LaunchedEffect(expanded) {
        if (lastExpanded[0] == expanded) return@LaunchedEffect
        lastExpanded[0] = expanded
        if (reducedMotion) return@LaunchedEffect
        scale.snapTo(POP_SCALE)
        scale.animateTo(if (held) POP_SCALE else 1f, spatialSpec)
    }
    LaunchedEffect(held) {
        scale.animateTo(if (held) POP_SCALE else 1f, spatialSpec)
    }

    val name = tooltip?.takeIf { it.isNotEmpty() }
    val click = {
        haptics.lightImpact()
        onClick()
    }
    val fab: @Composable () -> Unit = {
        AddFabSurface(
            onClick = click,
            enabled = enabled,
            size = size,
            scale = { scale.value },
            turn = { turn },
            containerColor = bg,
            contentColor = fg,
            icon = icon,
            interactionSource = interactionSource,
        )
    }

    if (name == null) {
        Box(modifier) { fab() }
    } else {
        AddFabTooltip(
            name = name,
            enabled = enabled,
            onClick = click,
            modifier = modifier,
            content = fab,
        )
    }
}

/**
 * The FAB itself: Material's `Surface`, as `FloatingActionButton` builds it
 * (a `Surface` with `Role.Button`), [scale]d and with its icon turned by
 * [turn] degrees; both are read while drawing.
 */
@Composable
private fun AddFabSurface(
    onClick: () -> Unit,
    enabled: Boolean,
    size: Dp,
    scale: () -> Float,
    turn: () -> Float,
    containerColor: Color,
    contentColor: Color,
    icon: ImageVector,
    interactionSource: MutableInteractionSource,
) {
    Surface(
        onClick = onClick,
        modifier = Modifier
            .size(size)
            .graphicsLayer {
                scaleX = scale()
                scaleY = scale()
            }
            // A button, as FloatingActionButton marks itself (FloatingActionButton.kt).
            .semantics { role = Role.Button },
        enabled = enabled,
        shape = CircleShape,
        color = containerColor,
        contentColor = contentColor,
        interactionSource = interactionSource,
    ) {
        Box(contentAlignment = Alignment.Center) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                modifier = Modifier
                    .size(28.dp)
                    .graphicsLayer { rotationZ = turn() },
                tint = contentColor,
            )
        }
    }
}

/**
 * [content] with a plain tooltip, [name], that a long press shows above
 * it, as one node for assistive tech: a button named [name], with the
 * long press. `TooltipBox` alone would add a node of its own around the
 * FAB, with the long press but no name (see `M3EShellNavBar`'s items).
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun AddFabTooltip(
    name: String,
    enabled: Boolean,
    onClick: () -> Unit,
    modifier: Modifier,
    content: @Composable () -> Unit,
) {
    val tooltipState = rememberTooltipState()
    val hapticFeedback = LocalHapticFeedback.current
    val scope = rememberCoroutineScope()
    // As the kit's nav bar: Flutter's Tooltip, around the Flutter kit's FAB,
    // vibrates as a long press opens it (Feedback.forLongPress, Android's
    // LONG_PRESS), when the kit's haptics are on.
    LaunchedEffect(tooltipState) {
        snapshotFlow { tooltipState.isVisible }.collect { visible ->
            if (visible && M3EHapticsConfig.enabled) {
                hapticFeedback.performHapticFeedback(HapticFeedbackType.LongPress)
            }
        }
    }
    Box(
        modifier = modifier.clearAndSetSemantics {
            role = Role.Button
            contentDescription = name
            onClick {
                if (enabled) onClick()
                enabled
            }
            if (!enabled) disabled()
            onLongClick {
                scope.launch { tooltipState.show() }
                true
            }
        },
    ) {
        TooltipBox(
            positionProvider = TooltipDefaults.rememberTooltipPositionProvider(TooltipAnchorPosition.Above),
            tooltip = { PlainTooltip { Text(name) } },
            state = tooltipState,
        ) {
            content()
        }
    }
}
