package com.m3e.uikit.components

import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Icon
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.minimumInteractiveComponentSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.theme.M3EMotion
import com.m3e.uikit.theme.M3EThemeTokens
import com.m3e.uikit.theme.m3eMotionSpec

/** How [M3ESelectablePillChip] draws its unselected state. */
enum class M3ESelectablePillStyle {
    /** Filled with the extended `insetSurfaceColor`, without an outline. */
    Filled,

    /**
     * Transparent with a 1dp `outlineVariant` outline; once selected, filled
     * as [Filled] is, without the outline.
     */
    FilledSelectedOutlineRest,
}

/**
 * A single borderless M3 Expressive selectable pill: each pill of
 * [M3ESelectablePillGroup], for a row of choices laid out by the app.
 *
 * A full pill in the `chipLabel` style, with 14dp by 8dp of padding (11dp
 * at the start when it has an [icon], drawn at 18dp, 7dp before [label]).
 * Selected it is `secondaryContainer` with `onSecondaryContainer` content;
 * otherwise as [style] says, with `onSurfaceVariant` content. Its colours
 * change with the theme's default effects spring
 * (`MaterialTheme.motionScheme`), or at once under reduced motion; it neither scales
 * nor changes shape. Disabled, it keeps its fill, as Compose's
 * `SegmentedButton` does (`SegmentedButtonDefaults.colors()`), so it still
 * shows which pill is selected; its label and icon are in Compose's disabled
 * colour, `onSurface` at 38%, and its outline, if any, in `onSurface` at
 * 12%, as a disabled chip's.
 *
 * To assistive tech it is a radio button that says whether it is selected,
 * as each item of Compose's single-choice `SegmentedButton`; put a row of
 * them in a `Modifier.selectableGroup()`. It is drawn at its own size but
 * takes at least 48x48dp in the layout, as Compose's `Surface(onClick)`
 * does. Its press ripple is in its content colour.
 *
 * @param selected whether this is the selected pill.
 * @param onSelect called when the pill is tapped while not [selected],
 *   after a selection haptic. The pill does not select itself: pass the
 *   new [selected].
 * @param label the pill's text.
 * @param modifier the [Modifier] for the pill.
 * @param enabled whether the pill takes taps; when false its content and
 *   outline are in the disabled colours and assistive tech hears that it is
 *   disabled.
 * @param onReselect called, with no haptic, when the pill is tapped while
 *   [selected]; such a tap does nothing when `null`.
 * @param icon an icon before [label], or `null` for none; decorative.
 * @param style how the pill draws its unselected state; it picks the
 *   defaults of [containerColor] and [border].
 * @param selectedContainerColor the fill while [selected].
 * @param selectedContentColor the label and icon colour while [selected].
 * @param containerColor the fill while not [selected]: `insetSurfaceColor`
 *   for [M3ESelectablePillStyle.Filled], transparent for
 *   [M3ESelectablePillStyle.FilledSelectedOutlineRest].
 * @param contentColor the label and icon colour while not [selected].
 * @param border the pill's outline, or `null` for none: by default a 1dp
 *   `outlineVariant` one while an
 *   [M3ESelectablePillStyle.FilledSelectedOutlineRest] pill is not
 *   [selected], and none otherwise.
 * @param enableHaptics whether selecting the pill plays its selection
 *   haptic. [com.m3e.uikit.platform.M3EHapticsConfig.enabled] turns off
 *   every haptic of the kit; this, this pill's only.
 */
@Composable
fun M3ESelectablePillChip(
    selected: Boolean,
    onSelect: () -> Unit,
    label: String,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    onReselect: (() -> Unit)? = null,
    icon: ImageVector? = null,
    style: M3ESelectablePillStyle = M3ESelectablePillStyle.Filled,
    selectedContainerColor: Color = MaterialTheme.colorScheme.secondaryContainer,
    selectedContentColor: Color = MaterialTheme.colorScheme.onSecondaryContainer,
    containerColor: Color = if (style == M3ESelectablePillStyle.Filled) {
        M3EThemeTokens.extendedColors.insetSurfaceColor
    } else {
        Color.Transparent
    },
    contentColor: Color = MaterialTheme.colorScheme.onSurfaceVariant,
    border: BorderStroke? = if (style == M3ESelectablePillStyle.FilledSelectedOutlineRest && !selected) {
        BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant)
    } else {
        null
    },
    enableHaptics: Boolean = true,
) {
    val typography = M3EThemeTokens.typography
    val haptics = rememberM3EHaptics()
    val reducedMotion = rememberReducedMotionEnabled()
    val bg by animateColorAsState(
        targetValue = if (selected) selectedContainerColor else containerColor,
        animationSpec = m3eMotionSpec(M3EMotion.DefaultEffects, reducedMotion),
        label = "pillChipBg",
    )
    val fg by animateColorAsState(
        targetValue = when {
            !enabled -> disabledContentColor(MaterialTheme.colorScheme)
            selected -> selectedContentColor
            else -> contentColor
        },
        animationSpec = m3eMotionSpec(M3EMotion.DefaultEffects, reducedMotion),
        label = "pillChipFg",
    )

    // The pill's content colour, as a Surface's contentColor (Surface.kt:358),
    // so its ripple takes the label's colour (Ripple.kt:769-781), as
    // SegmentedButton's and a selected FilterChip's do.
    CompositionLocalProvider(LocalContentColor provides fg) {
        Row(
            modifier = modifier
                // Before the clip, in the order of the selectable Surface (Surface.kt:359):
                // a 48dp touch target around the drawn pill.
                .minimumInteractiveComponentSize()
                .clip(CircleShape)
                .background(bg)
                .then(
                    when {
                        border == null -> Modifier
                        // A disabled chip's outline (FilterChip's disabledBorderColor).
                        !enabled -> Modifier.border(
                            border.width,
                            MaterialTheme.colorScheme.onSurface.copy(alpha = 0.12f),
                            CircleShape,
                        )
                        else -> Modifier.border(border, CircleShape)
                    },
                )
                // A radio button, as SegmentedButton's (SegmentedButton.kt:239).
                .selectable(selected = selected, enabled = enabled, role = Role.RadioButton) {
                    if (selected) {
                        onReselect?.invoke()
                    } else {
                        if (enableHaptics) haptics.selectionClick()
                        onSelect()
                    }
                }
                .padding(start = if (icon == null) 14.dp else 11.dp, top = 8.dp, end = 14.dp, bottom = 8.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            if (icon != null) {
                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    tint = fg,
                    modifier = Modifier.size(18.dp),
                )
                Spacer(Modifier.width(7.dp))
            }
            Text(
                text = label,
                // Last in the row, it gets the space the icon leaves, and
                // wraps rather than pushing the pill past it. Not weighted:
                // in a row of unbounded width, such as a scrolling one, a
                // weighted label would get none.
                style = typography.chipLabel,
                color = fg,
            )
        }
    }
}
