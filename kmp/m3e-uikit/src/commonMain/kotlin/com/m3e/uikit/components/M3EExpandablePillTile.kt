package com.m3e.uikit.components

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.expandVertically
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.shrinkVertically
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.ExpandMore
import androidx.compose.material3.Icon
import androidx.compose.material3.ListItem
import androidx.compose.material3.ListItemDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.collapse
import androidx.compose.ui.semantics.expand
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.rememberM3EHaptics
import com.m3e.uikit.platform.rememberReducedMotionEnabled
import com.m3e.uikit.primitives.M3EIconBadge
import com.m3e.uikit.theme.M3EMotion
import com.m3e.uikit.theme.M3EThemeTokens
import com.m3e.uikit.theme.m3eMotionSpec

/**
 * A settings row that shows the current choice as a pill badge and, when
 * tapped, opens an [M3ESelectablePillGroup] of the choices inline below
 * it, instead of interrupting the flow with a bottom sheet.
 *
 * The row is Material's clickable `ListItem` on a transparent container:
 * an [M3EIconBadge] of [icon], [title] in the `listTitle` style over
 * [subtitle] in the `supporting` style (one line, ending in an ellipsis),
 * and at the end [selectedBadgeLabel] in the `label` style on a
 * `primaryContainer` pill, then a chevron that turns over as the tile
 * opens. The choices open and close, sliding and fading, and the chevron
 * turns, with the theme's default springs (`MaterialTheme.motionScheme`:
 * spatial for the size and the turn, effects for the fade); under reduced
 * motion they appear and go at once.
 *
 * The tile keeps whether it is open itself, across configuration changes.
 * A tap on the row opens or closes it, after a selection haptic. Picking a
 * choice plays the group's selection haptic, calls [onSelect] and closes
 * the tile; tapping the current choice only closes it.
 *
 * To assistive tech the row is one clickable element, with the expand or
 * collapse action that says which it would do, as Material's bottom sheet
 * offers.
 *
 * @param icon the row's leading icon, in an [M3EIconBadge]; decorative.
 * @param title the row's title.
 * @param items the choices, a pill each, in order from the start side.
 * @param selected the current choice, compared with [items] by equality.
 * @param labelOf the text of a choice's pill.
 * @param selectedBadgeLabel the text of the badge at the row's end, which
 *   shows the current choice.
 * @param onSelect called with the choice the user picks, when it is not
 *   [selected]; the tile then closes. The tile does not change its own
 *   choice: pass the new [selected] and [selectedBadgeLabel].
 * @param modifier the [Modifier] for the tile, which fills the width it is
 *   given.
 * @param subtitle a line under [title], or `null` (or blank) for none.
 * @param enableHaptics whether the tile plays its selection haptics, when
 *   the row is tapped and when a choice is picked.
 *   [com.m3e.uikit.platform.M3EHapticsConfig.enabled] turns off every
 *   haptic of the kit; this, this tile's only.
 */
@Composable
fun <T> M3EExpandablePillTile(
    icon: ImageVector,
    title: String,
    items: List<T>,
    selected: T,
    labelOf: (T) -> String,
    selectedBadgeLabel: String,
    onSelect: (T) -> Unit,
    modifier: Modifier = Modifier,
    subtitle: String? = null,
    enableHaptics: Boolean = true,
) {
    val cs = MaterialTheme.colorScheme
    val typography = M3EThemeTokens.typography
    val haptics = rememberM3EHaptics()
    val reducedMotion = rememberReducedMotionEnabled()
    var expanded by rememberSaveable { mutableStateOf(false) }

    fun toggle() {
        if (enableHaptics) haptics.selectionClick()
        expanded = !expanded
    }

    val chevronTurn by animateFloatAsState(
        targetValue = if (expanded) 180f else 0f,
        animationSpec = m3eMotionSpec(M3EMotion.DefaultSpatial, reducedMotion),
        label = "pillTileChevron",
    )

    // Large text puts the badge under the title and the subtitle, which
    // then wraps, as a setting row's value.
    val stacked = stacksForLargeText()
    val badge: @Composable (Modifier) -> Unit = { badgeModifier ->
        Text(
            text = selectedBadgeLabel,
            modifier = badgeModifier
                .background(cs.primaryContainer, CircleShape)
                .padding(horizontal = 10.dp, vertical = 4.dp),
            style = typography.label,
            color = cs.onPrimaryContainer,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
    }

    Column(modifier = modifier.fillMaxWidth()) {
        ListItem(
            onClick = ::toggle,
            // Flutter's ListTile marks its expanded state, which Android
            // offers as these actions (Compose has no expanded property).
            modifier = Modifier.semantics {
                if (expanded) {
                    collapse {
                        toggle()
                        true
                    }
                } else {
                    expand {
                        toggle()
                        true
                    }
                }
            },
            leadingContent = { M3EIconBadge(icon = icon) },
            trailingContent = {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    if (!stacked) {
                        // What the chevron leaves, on one line, so that a
                        // long badge never pushes the chevron out.
                        badge(Modifier.weight(1f, fill = false))
                        Spacer(Modifier.width(6.dp))
                    }
                    Icon(
                        imageVector = Icons.Rounded.ExpandMore,
                        contentDescription = null,
                        modifier = Modifier.graphicsLayer { rotationZ = chevronTurn },
                    )
                }
            },
            supportingContent = if (subtitle.isNullOrBlank() && !stacked) {
                null
            } else {
                {
                    Column {
                        if (!subtitle.isNullOrBlank()) {
                            Text(
                                text = subtitle,
                                style = typography.supporting,
                                color = cs.onSurfaceVariant,
                                maxLines = if (stacked) Int.MAX_VALUE else 1,
                                overflow = TextOverflow.Ellipsis,
                            )
                        }
                        if (stacked) badge(Modifier.padding(top = 4.dp))
                    }
                }
            },
            // On the card or page behind it, as Flutter's ListTile.
            colors = ListItemDefaults.colors(containerColor = Color.Transparent),
        ) {
            Text(text = title, style = typography.listTitle, color = cs.onSurface)
        }
        AnimatedVisibility(
            visible = expanded,
            // Revealed from the top down, as Flutter's AnimatedCrossFade
            // (topCenter) grows.
            enter = expandVertically(
                m3eMotionSpec(M3EMotion.DefaultSpatial, reducedMotion),
                expandFrom = Alignment.Top,
            ) + fadeIn(m3eMotionSpec(M3EMotion.DefaultEffects, reducedMotion)),
            exit = shrinkVertically(
                m3eMotionSpec(M3EMotion.DefaultSpatial, reducedMotion),
                shrinkTowards = Alignment.Top,
            ) + fadeOut(m3eMotionSpec(M3EMotion.DefaultEffects, reducedMotion)),
        ) {
            M3ESelectablePillGroup(
                items = items,
                selected = selected,
                labelOf = labelOf,
                onSelect = { item ->
                    onSelect(item)
                    expanded = false
                },
                modifier = Modifier.padding(start = 16.dp, top = 4.dp, end = 16.dp, bottom = 16.dp),
                // Tapping the current choice closes the tile too.
                onReselect = { expanded = false },
                enableHaptics = enableHaptics,
            )
        }
    }
}
