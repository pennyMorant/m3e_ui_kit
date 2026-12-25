package com.m3e.uikit.shell

import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.runtime.Immutable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

/**
 * The look and behaviour of [M3EShellNavBar] (and of [M3ENavBar]'s floating
 * bar) that an app may change. Every property has a default, which is the
 * bar as it is without a style; a colour left [Color.Unspecified] is the
 * colour scheme's role named below.
 *
 * @property containerColor the bar's fill: `surfaceContainer` when
 *   unspecified.
 * @property indicatorColor the fill of the pill behind the current
 *   destination: `secondaryContainer` when unspecified.
 * @property selectedContentColor the icon and label colour of the
 *   highlighted destination (the current one, or the one under the pill
 *   while it is dragged): `onSecondaryContainer` when unspecified.
 * @property unselectedContentColor the icon and label colour of the other
 *   destinations: `onSurfaceVariant` when unspecified.
 * @property shadowColor the colour of the bar's shadow: the scheme's
 *   `scrim` (the tone of Flutter's `ColorScheme.shadow`) at 20% alpha, 45%
 *   in a dark theme, when unspecified.
 * @property labelStyle the text style of the current destination's label,
 *   whose colour the bar sets; the kit's `segmentLabel` when `null`.
 * @property elevation the bar's elevation, which sets the size of its
 *   shadow.
 * @property minHeight the bar's least height, [contentPadding] included.
 * @property contentPadding the space between the bar's edge and its
 *   destinations.
 * @property itemSpacing the space between two destinations.
 * @property iconSize the size of the destinations' icons.
 * @property maxLabelWidth the widest the current destination's label gets;
 *   a longer label ends in an ellipsis.
 * @property dragScale how much the pill grows while it is dragged: its
 *   scale while held still. It stretches wider and flatter the faster it
 *   moves.
 * @property snapDurationMillis how long a destination's label and padding
 *   take to expand or collapse, in milliseconds.
 * @property enableDrag whether the pill can be dragged across the
 *   destinations, selecting the one it is released over. When false, only
 *   taps select.
 * @property enableHaptics whether the bar plays its selection haptics (a
 *   tap that selects a destination, a drag that starts or moves onto
 *   another one) and its tooltips' long-press haptic. The bar's haptics
 *   also follow [com.m3e.uikit.platform.M3EHapticsConfig.enabled].
 * @property showSelectedLabel whether the current destination shows its
 *   label beside its icon. When false, every destination shows its icon
 *   alone; assistive tech still hears each one's label.
 */
@Immutable
data class M3EShellNavBarStyle(
    val containerColor: Color = Color.Unspecified,
    val indicatorColor: Color = Color.Unspecified,
    val selectedContentColor: Color = Color.Unspecified,
    val unselectedContentColor: Color = Color.Unspecified,
    val shadowColor: Color = Color.Unspecified,
    val labelStyle: TextStyle? = null,
    val elevation: Dp = 6.dp,
    val minHeight: Dp = 64.dp,
    val contentPadding: PaddingValues = PaddingValues(8.dp),
    val itemSpacing: Dp = 4.dp,
    val iconSize: Dp = 22.dp,
    val maxLabelWidth: Dp = 120.dp,
    val dragScale: Float = 1.02f,
    val snapDurationMillis: Int = 220,
    val enableDrag: Boolean = true,
    val enableHaptics: Boolean = true,
    val showSelectedLabel: Boolean = true,
)
