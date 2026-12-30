package com.m3e.uikit.shell

import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material.icons.rounded.Close
import androidx.compose.material3.FloatingActionButtonMenu
import androidx.compose.material3.FloatingActionButtonMenuItem
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.material3.ToggleFloatingActionButton
import androidx.compose.material3.ToggleFloatingActionButtonDefaults
import androidx.compose.material3.ToggleFloatingActionButtonDefaults.animateIcon
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.graphics.vector.rememberVectorPainter
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.M3EString
import com.m3e.uikit.platform.SystemBackHandler
import com.m3e.uikit.platform.m3eString
import com.m3e.uikit.platform.rememberM3EHaptics

/**
 * An item of [M3EExpandableFab]'s menu.
 *
 * @property label the item's text, which also names it for assistive tech.
 * @property icon the item's icon; decorative.
 * @property onClick called when the item is clicked, after a selection
 *   haptic. The menu stays open: close it by setting the FAB's `expanded`
 *   to false.
 */
@Immutable
data class M3EFabAction(
    val label: String,
    val icon: ImageVector,
    val onClick: () -> Unit,
)

/** The FAB starts as tall as [M3EShellNavBar] (64.dp) so the two line up. */
private val FabSize = 64.dp
private val FabCornerRadius = 22.dp

/**
 * The FAB beside [M3EShellNavBar]: Material's own `ToggleFloatingActionButton`
 * in a `FloatingActionButtonMenu` that opens [actions] above it.
 *
 * Everything but the closed size is the official component's: the colors, the
 * shape change to the round close button, the staggered item animation and
 * the expressive springs. Closed, the button is 64.dp with 22.dp corners
 * instead of Material's 56.dp/16.dp, to match the floating bar's height.
 *
 * Like `FloatingActionButtonMenu`, it keeps Material's FAB margins (16.dp at
 * the sides and below the button), so put it at the bottom end of the screen
 * without margins of its own.
 *
 * The system's back closes the open menu, before it leaves the page.
 *
 * The button is named [openContentDescription] while closed and
 * [closeContentDescription] while open.
 *
 * @param expanded whether the menu is open; the button shows a close icon
 *   while it is.
 * @param onToggle called when the button is clicked, after a light-impact
 *   haptic, and by the system's back while the menu is open; flip [expanded]
 *   there.
 * @param actions the menu's items, in order, shown above the button while
 *   the menu is open.
 * @param modifier the [Modifier] for the menu, button included.
 * @param openContentDescription the button's name while the menu is closed:
 *   "Quick actions" by default, or in Chinese "快捷操作" (the device's
 *   language picks it; pass the app's own translation for others).
 * @param closeContentDescription the button's name while the menu is open:
 *   "Close actions" by default, or in Chinese "关闭操作" / "關閉操作".
 */
@Composable
fun M3EExpandableFab(
    expanded: Boolean,
    onToggle: () -> Unit,
    actions: List<M3EFabAction>,
    modifier: Modifier = Modifier,
    openContentDescription: String = m3eString(M3EString.QuickActions),
    closeContentDescription: String = m3eString(M3EString.CloseActions),
) {
    val haptics = rememberM3EHaptics()

    // Back closes the menu first, as Compose's sample of it has it.
    SystemBackHandler(enabled = expanded, onBack = onToggle)

    FloatingActionButtonMenu(
        expanded = expanded,
        modifier = modifier,
        button = {
            ToggleFloatingActionButton(
                checked = expanded,
                onCheckedChange = {
                    haptics.lightImpact()
                    onToggle()
                },
                modifier = Modifier.semantics {
                    contentDescription = if (expanded) closeContentDescription else openContentDescription
                },
                containerSize = ToggleFloatingActionButtonDefaults.containerSize(FabSize),
                containerCornerRadius =
                    ToggleFloatingActionButtonDefaults.containerCornerRadius(FabCornerRadius),
            ) {
                val icon by remember {
                    derivedStateOf {
                        if (checkedProgress > 0.5f) Icons.Rounded.Close else Icons.Rounded.Add
                    }
                }
                Icon(
                    painter = rememberVectorPainter(icon),
                    contentDescription = null,
                    modifier = Modifier.animateIcon({ checkedProgress }),
                )
            }
        },
    ) {
        actions.forEach { action ->
            FloatingActionButtonMenuItem(
                onClick = {
                    haptics.selectionClick()
                    action.onClick()
                },
                text = { Text(action.label) },
                icon = { Icon(action.icon, contentDescription = null) },
            )
        }
    }
}
