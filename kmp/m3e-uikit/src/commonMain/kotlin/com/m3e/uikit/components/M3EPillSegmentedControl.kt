package com.m3e.uikit.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Icon
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.minimumInteractiveComponentSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.theme.M3EThemeTokens
import com.m3e.uikit.theme.M3EMotion
import com.m3e.uikit.theme.m3eMotionSpec


/**
 * A segment of [M3EPillSegmentedControl].
 *
 * @property value the value the segment stands for; the control selects the
 *   segment whose value equals its own `value`.
 * @property label the segment's text, on one line, ellipsized when too long.
 * @property icon a 14dp icon before [label], or `null` for none; decorative.
 */
@Immutable
data class M3EPillSegmentItem<T>(
    val value: T,
    val label: String,
    val icon: ImageVector? = null,
)

/**
 * Counterpart of the Flutter kit's `M3EPillSegmentedControl`.
 *
 * - Selected segment morphs to a full pill (corners of half [height]).
 * - Unselected segments use outer pill corners and `6.dp` inner corners.
 * - Separated by `3.dp` transparent gap. The corners move with the theme's
 *   fast spatial spring and the colours with its default effects spring
 *   (`MaterialTheme.motionScheme`), as Material's buttons morph.
 * - Each segment is drawn [height] high but takes at least 48dp in the
 *   layout, as Compose's `SegmentedButton` (40dp drawn inside its 48dp
 *   touch target), so the control is 48dp high at the default 40dp.
 * - Under reduced motion the colours and corners change at once.
 *
 * For assistive tech the segments are tabs of one selectable group.
 *
 * @param value the selected value; the segment whose [M3EPillSegmentItem.value]
 *   equals it is selected, and none is when no segment's does.
 * @param items the segments, in order. When empty, nothing is drawn.
 * @param onValueChange called with a segment's value when it is tapped and
 *   not already selected, after a selection haptic.
 * @param modifier the [Modifier] for the control.
 * @param height the segments' drawn height; their outer corners are half of
 *   it.
 * @param dividerWidth the transparent gap between two segments.
 * @param equalWidth whether the control fills the width it is given and
 *   shares it equally among the segments; when false each segment is as wide
 *   as its content. Not used when [scrollable].
 * @param scrollable whether the segments, each as wide as its content,
 *   scroll horizontally when they do not fit.
 * @param selectedColor the selected segment's container colour.
 * @param unselectedColor the other segments' container colour.
 * @param selectedForegroundColor the selected segment's label and icon
 *   colour.
 * @param unselectedForegroundColor the other segments' label and icon colour.
 */
@Composable
fun <T> M3EPillSegmentedControl(
    value: T,
    items: List<M3EPillSegmentItem<T>>,
    onValueChange: (T) -> Unit,
    modifier: Modifier = Modifier,
    height: Dp = 40.dp,
    dividerWidth: Dp = 3.dp,
    equalWidth: Boolean = true,
    scrollable: Boolean = false,
    selectedColor: Color = MaterialTheme.colorScheme.primary,
    unselectedColor: Color = M3EThemeTokens.extendedColors.insetSurfaceColor,
    selectedForegroundColor: Color = MaterialTheme.colorScheme.onPrimary,
    unselectedForegroundColor: Color = MaterialTheme.colorScheme.onSurfaceVariant,
) {
    if (items.isEmpty()) return

    val haptics = rememberM3EHaptics()
    val reducedMotion = rememberReducedMotionEnabled()
    val useEqualWidth = if (scrollable) false else equalWidth

    val rowModifier = modifier
        .then(if (useEqualWidth) Modifier.fillMaxWidth() else Modifier)
        .then(if (scrollable) Modifier.horizontalScroll(rememberScrollState()) else Modifier)
        // As Compose's TabRow: one selected tab of the group.
        .selectableGroup()

    Row(
        modifier = rowModifier,
        horizontalArrangement = Arrangement.spacedBy(dividerWidth),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        items.forEachIndexed { index, item ->
            val isFirst = index == 0
            val isLast = index == items.lastIndex
            val selected = item.value == value

            SegmentPillItem(
                selected = selected,
                label = item.label,
                icon = item.icon,
                isFirst = isFirst,
                isLast = isLast,
                height = height,
                reducedMotion = reducedMotion,
                selectedColor = selectedColor,
                unselectedColor = unselectedColor,
                selectedFg = selectedForegroundColor,
                unselectedFg = unselectedForegroundColor,
                modifier = if (useEqualWidth) Modifier.weight(1f) else Modifier,
                onClick = {
                    if (!selected) {
                        haptics.selectionClick()
                        onValueChange(item.value)
                    }
                },
            )
        }
    }
}

@Composable
private fun SegmentPillItem(
    selected: Boolean,
    label: String,
    icon: ImageVector?,
    isFirst: Boolean,
    isLast: Boolean,
    height: Dp,
    reducedMotion: Boolean,
    selectedColor: Color,
    unselectedColor: Color,
    selectedFg: Color,
    unselectedFg: Color,
    modifier: Modifier = Modifier,
    onClick: () -> Unit,
) {
    val morphSpec = m3eMotionSpec<Dp>(M3EMotion.FastSpatial, reducedMotion)
    val colorSpec = m3eMotionSpec<Color>(M3EMotion.DefaultEffects, reducedMotion)
    val typography = M3EThemeTokens.typography
    val pillRadius = height / 2

    val targetStartRadius = if (selected || isFirst) pillRadius else 6.dp
    val targetEndRadius = if (selected || isLast) pillRadius else 6.dp

    val startRadius by animateDpAsState(
        targetValue = targetStartRadius,
        animationSpec = morphSpec,
        label = "segStartRadius",
    )
    val endRadius by animateDpAsState(
        targetValue = targetEndRadius,
        animationSpec = morphSpec,
        label = "segEndRadius",
    )
    val bgColor by animateColorAsState(
        targetValue = if (selected) selectedColor else unselectedColor,
        animationSpec = colorSpec,
        label = "segBg",
    )
    val fgColor by animateColorAsState(
        targetValue = if (selected) selectedFg else unselectedFg,
        animationSpec = colorSpec,
        label = "segFg",
    )

    val shape = RoundedCornerShape(
        topStart = startRadius,
        bottomStart = startRadius,
        topEnd = endRadius,
        bottomEnd = endRadius,
    )

    // The segment's content colour, as SegmentedButton gives its Surface
    // (SegmentedButton.kt:244-245), so its ripple takes the label's colour.
    CompositionLocalProvider(LocalContentColor provides fgColor) {
        Row(
            modifier = modifier
                // As SegmentedButton, a Surface(selected, onClick) (SegmentedButton.kt:230-239,
                // Surface.kt:359): the 48dp touch target around the drawn segment.
                .minimumInteractiveComponentSize()
                .height(height)
                .clip(shape)
                .background(bgColor)
                .selectable(selected = selected, role = Role.Tab, onClick = onClick)
                .padding(horizontal = 12.dp),
            horizontalArrangement = Arrangement.Center,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            if (icon != null) {
                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    tint = fgColor,
                    modifier = Modifier.size(14.dp),
                )
                Spacer(Modifier.width(5.dp))
            }
            Text(
                text = label,
                style = typography.segmentLabel,
                color = fgColor,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        }
    }
}
