package com.m3e.uikit.shell

import androidx.compose.material3.Icon
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier

/** Which bottom navigation bar [M3ENavBar] shows. */
enum class M3ENavBarVariant {
    /** The kit's own floating capsule ([M3EShellNavBar]) with a draggable indicator pill. */
    Floating,

    /** The official Material component (`NavigationBar`), with its standard look and behavior. */
    Standard,
}

/**
 * Bottom navigation that shows either the kit's floating bar or the official
 * Material navigation bar for the same destinations. The app picks one with
 * [variant].
 *
 * The two are placed differently:
 * - [M3ENavBarVariant.Standard] spans the full width and pads itself for the
 *   navigation bar inset. Put it in `Scaffold(bottomBar = …)`.
 * - [M3ENavBarVariant.Floating] floats over the content. Place it yourself,
 *   for example at the bottom of a `Box` with `navigationBarsPadding()`.
 *
 * @param onPreviewIndexChanged floating bar only: the destination under the
 *   pill while dragging, and `null` when the drag ends.
 */
@Composable
fun M3ENavBar(
    currentIndex: Int,
    destinations: List<M3ENavDestination>,
    onDestinationSelected: (Int) -> Unit,
    modifier: Modifier = Modifier,
    variant: M3ENavBarVariant = M3ENavBarVariant.Floating,
    onPreviewIndexChanged: ((Int?) -> Unit)? = null,
) {
    when (variant) {
        M3ENavBarVariant.Floating -> M3EShellNavBar(
            currentIndex = currentIndex,
            destinations = destinations,
            onDestinationSelected = onDestinationSelected,
            modifier = modifier,
            onPreviewIndexChanged = onPreviewIndexChanged,
        )
        // Material 3's NavigationBar is the official bar in this Compose
        // version; the Expressive ShortNavigationBar needs Material3 1.4+.
        M3ENavBarVariant.Standard -> NavigationBar(modifier = modifier) {
            destinations.forEachIndexed { index, destination ->
                val selected = index == currentIndex
                NavigationBarItem(
                    selected = selected,
                    onClick = { onDestinationSelected(index) },
                    icon = {
                        Icon(
                            imageVector = if (selected) destination.selectedIcon else destination.icon,
                            contentDescription = null, // the label names it
                        )
                    },
                    label = { Text(destination.label) },
                )
            }
        }
    }
}
