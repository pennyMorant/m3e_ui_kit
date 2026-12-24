package com.m3e.uikit.shell

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.animation.expandHorizontally
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.shrinkHorizontally
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.layout.positionInParent
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.theme.M3EThemeTokens
import kotlinx.coroutines.launch
import kotlin.math.abs
import kotlin.math.roundToInt

private val EaseOutCubic = CubicBezierEasing(0.33f, 1f, 0.68f, 1f)

@Immutable
data class M3ENavDestination(
    val label: String,
    val icon: ImageVector,
    val selectedIcon: ImageVector = icon,
)

private data class SlotBounds(
    val leftPx: Float,
    val widthPx: Float,
) {
    val centerPx: Float get() = leftPx + widthPx / 2f
}

/**
 * 1:1 Compose Multiplatform port of Flutter's floating capsule `ShellNavBar`.
 *
 * Visual & motion specs:
 * - Outer capsule: `surfaceContainer`, `CircleShape`, `minHeight = 64.dp`,
 *   `padding = 8.dp`, `elevation = 6.dp`, `0.6.dp` `outlineVariant`
 *   (alpha 0.30 light / 0.22 dark).
 * - Sliding pill: `secondaryContainer`, `CircleShape`, spring snap on tap/release,
 *   drag squeeze/stretch (`scaleX = 1.06f, scaleY = 0.94f`), drag-only `0.6.dp`
 *   `onSecondaryContainer` outline (0.08 light / 0.14 dark) + soft shadow.
 * - Items: zero ripple (`indication = null`), `160ms` color morph, `220ms`
 *   expanding label, subtle icon bounce on highlight.
 */
@Composable
fun M3EShellNavBar(
    currentIndex: Int,
    destinations: List<M3ENavDestination>,
    onDestinationSelected: (Int) -> Unit,
    modifier: Modifier = Modifier,
) {
    if (destinations.isEmpty()) return

    val cs = MaterialTheme.colorScheme
    val isDark = !M3EThemeTokens.extendedColors.isLight
    val reducedMotion = rememberReducedMotionEnabled()
    val haptics = rememberM3EHaptics()
    val density = LocalDensity.current
    val scope = rememberCoroutineScope()

    val slots = remember(destinations.size) { mutableStateMapOf<Int, SlotBounds>() }
    var isDragging by remember { mutableStateOf(false) }
    var dragCenterPx by remember { mutableFloatStateOf(0f) }
    var dragPreviewIndex by remember { mutableIntStateOf(currentIndex) }

    val pillLeft = remember { Animatable(0f) }
    val pillWidth = remember { Animatable(0f) }
    var hasInitializedPill by remember { mutableStateOf(false) }

    val activeSlot = slots[currentIndex]

    LaunchedEffect(currentIndex, activeSlot, isDragging) {
        val target = activeSlot ?: return@LaunchedEffect
        if (isDragging) return@LaunchedEffect

        if (!hasInitializedPill || reducedMotion) {
            pillLeft.snapTo(target.leftPx)
            pillWidth.snapTo(target.widthPx)
            hasInitializedPill = true
        } else {
            launch {
                pillLeft.animateTo(
                    targetValue = target.leftPx,
                    animationSpec = spring(dampingRatio = 0.80f, stiffness = 420f),
                )
            }
            launch {
                pillWidth.animateTo(
                    targetValue = target.widthPx,
                    animationSpec = spring(dampingRatio = 0.82f, stiffness = 420f),
                )
            }
        }
    }

    val pillScaleX by animateFloatAsState(
        targetValue = if (isDragging) 1.06f else 1f,
        animationSpec = tween(if (reducedMotion) 0 else 110, easing = EaseOutCubic),
        label = "pillScaleX",
    )
    val pillScaleY by animateFloatAsState(
        targetValue = if (isDragging) 0.94f else 1f,
        animationSpec = tween(if (reducedMotion) 0 else 110, easing = EaseOutCubic),
        label = "pillScaleY",
    )

    val highlightedIndex = if (isDragging) dragPreviewIndex else currentIndex

    Surface(
        modifier = modifier.pointerInput(destinations.size, currentIndex) {
            detectHorizontalDragGestures(
                onDragStart = { offset ->
                    if (slots.size != destinations.size) return@detectHorizontalDragGestures
                    val first = slots[0] ?: return@detectHorizontalDragGestures
                    val last = slots[destinations.lastIndex] ?: return@detectHorizontalDragGestures
                    isDragging = true
                    dragPreviewIndex = currentIndex
                    val clampedCenter = offset.x.coerceIn(
                        first.leftPx + pillWidth.value / 2f,
                        last.leftPx + last.widthPx - pillWidth.value / 2f,
                    )
                    dragCenterPx = clampedCenter
                    scope.launch {
                        pillLeft.snapTo(clampedCenter - pillWidth.value / 2f)
                    }
                    haptics.lightImpact()
                },
                onHorizontalDrag = { change, dragAmount ->
                    if (!isDragging || slots.size != destinations.size) return@detectHorizontalDragGestures
                    change.consume()
                    val first = slots[0] ?: return@detectHorizontalDragGestures
                    val last = slots[destinations.lastIndex] ?: return@detectHorizontalDragGestures
                    val halfW = pillWidth.value / 2f
                    dragCenterPx = (dragCenterPx + dragAmount).coerceIn(
                        first.leftPx + halfW,
                        last.leftPx + last.widthPx - halfW,
                    )
                    scope.launch {
                        pillLeft.snapTo(dragCenterPx - halfW)
                    }
                    val nearest = slots.entries.minByOrNull { (_, bounds) ->
                        abs(bounds.centerPx - dragCenterPx)
                    }?.key ?: currentIndex
                    if (nearest != dragPreviewIndex) {
                        dragPreviewIndex = nearest
                        haptics.selectionClick()
                    }
                },
                onDragEnd = {
                    if (!isDragging) return@detectHorizontalDragGestures
                    val target = dragPreviewIndex
                    isDragging = false
                    if (target != currentIndex) {
                        onDestinationSelected(target)
                    }
                },
                onDragCancel = {
                    isDragging = false
                    dragPreviewIndex = currentIndex
                },
            )
        },
        shape = CircleShape,
        color = cs.surfaceContainer,
        shadowElevation = 6.dp,
        border = BorderStroke(
            width = 0.6.dp,
            color = cs.outlineVariant.copy(alpha = if (isDark) 0.22f else 0.30f),
        ),
    ) {
        Box(
            modifier = Modifier
                .defaultMinSize(minHeight = 64.dp)
                .padding(8.dp),
            contentAlignment = Alignment.CenterStart,
        ) {
            if (hasInitializedPill && pillWidth.value > 0f) {
                val pillWidthDp = with(density) { pillWidth.value.toDp() }
                Box(
                    modifier = Modifier
                        .offset { IntOffset(pillLeft.value.roundToInt(), 0) }
                        .width(pillWidthDp)
                        .height(48.dp)
                        .graphicsLayer {
                            scaleX = pillScaleX
                            scaleY = pillScaleY
                        }
                        .then(
                            if (isDragging) {
                                Modifier.shadow(
                                    elevation = 6.dp,
                                    shape = CircleShape,
                                    ambientColor = cs.scrim.copy(alpha = if (isDark) 0.34f else 0.14f),
                                    spotColor = cs.scrim.copy(alpha = if (isDark) 0.34f else 0.14f),
                                )
                            } else {
                                Modifier
                            },
                        )
                        .background(color = cs.secondaryContainer, shape = CircleShape)
                        .then(
                            if (isDragging) {
                                Modifier.border(
                                    width = 0.6.dp,
                                    color = cs.onSecondaryContainer.copy(
                                        alpha = if (isDark) 0.14f else 0.08f,
                                    ),
                                    shape = CircleShape,
                                )
                            } else {
                                Modifier
                            },
                        ),
                )
            }

            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(4.dp),
            ) {
                destinations.forEachIndexed { index, destination ->
                    val expanded = index == currentIndex
                    val highlighted = index == highlightedIndex
                    FloatingNavItem(
                        destination = destination,
                        expanded = expanded,
                        highlighted = highlighted,
                        reducedMotion = reducedMotion,
                        onPositioned = { left, width ->
                            slots[index] = SlotBounds(leftPx = left, widthPx = width)
                        },
                        onClick = {
                            if (index != currentIndex) {
                                haptics.selectionClick()
                                onDestinationSelected(index)
                            }
                        },
                    )
                }
            }
        }
    }
}

@Composable
private fun FloatingNavItem(
    destination: M3ENavDestination,
    expanded: Boolean,
    highlighted: Boolean,
    reducedMotion: Boolean,
    onPositioned: (leftPx: Float, widthPx: Float) -> Unit,
    onClick: () -> Unit,
) {
    val cs = MaterialTheme.colorScheme
    val typography = M3EThemeTokens.typography
    val targetFg = if (highlighted) cs.onSecondaryContainer else cs.onSurfaceVariant

    val fgColor by animateColorAsState(
        targetValue = targetFg,
        animationSpec = tween(if (reducedMotion) 0 else 160, easing = EaseOutCubic),
        label = "navItemFg",
    )
    val horizontalPadding by animateDpAsState(
        targetValue = if (expanded) 16.dp else 12.dp,
        animationSpec = tween(if (reducedMotion) 0 else 220, easing = EaseOutCubic),
        label = "navItemPad",
    )
    val iconScale = remember { Animatable(1f) }
    LaunchedEffect(highlighted) {
        if (highlighted && !reducedMotion) {
            iconScale.snapTo(0.88f)
            iconScale.animateTo(
                targetValue = 1f,
                animationSpec = spring(dampingRatio = 0.52f, stiffness = 520f),
            )
        } else {
            iconScale.snapTo(1f)
        }
    }

    val interactionSource = remember { MutableInteractionSource() }

    Row(
        modifier = Modifier
            .onGloballyPositioned { coords ->
                onPositioned(coords.positionInParent().x, coords.size.width.toFloat())
            }
            .semantics { selected = expanded }
            .defaultMinSize(minWidth = 48.dp, minHeight = 48.dp)
            .height(48.dp)
            .clickable(
                interactionSource = interactionSource,
                indication = null, // NoSplash matching Flutter ShellNavBar
                role = Role.Tab,
                onClick = onClick,
            )
            .padding(horizontal = horizontalPadding),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.Center,
    ) {
        Icon(
            imageVector = if (highlighted) destination.selectedIcon else destination.icon,
            contentDescription = destination.label,
            tint = fgColor,
            modifier = Modifier
                .size(22.dp)
                .graphicsLayer {
                    scaleX = iconScale.value
                    scaleY = iconScale.value
                },
        )
        AnimatedVisibility(
            visible = expanded,
            enter = fadeIn(tween(if (reducedMotion) 0 else 190, easing = EaseOutCubic)) +
                expandHorizontally(
                    animationSpec = tween(if (reducedMotion) 0 else 220, easing = EaseOutCubic),
                    expandFrom = Alignment.Start,
                ),
            exit = fadeOut(tween(if (reducedMotion) 0 else 90, easing = EaseOutCubic)) +
                shrinkHorizontally(
                    animationSpec = tween(if (reducedMotion) 0 else 220, easing = EaseOutCubic),
                    shrinkTowards = Alignment.Start,
                ),
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Spacer(Modifier.width(8.dp))
                Text(
                    text = destination.label,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    style = typography.segmentLabel,
                    color = fgColor,
                    modifier = Modifier.widthIn(max = 120.dp),
                )
            }
        }
    }
}
