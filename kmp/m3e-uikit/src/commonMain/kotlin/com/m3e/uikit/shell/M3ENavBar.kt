package com.m3e.uikit.shell

import androidx.compose.material3.Icon
import androidx.compose.material3.ShortNavigationBar
import androidx.compose.material3.ShortNavigationBarItem
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier

/** Which bottom navigation bar [M3ENavBar] shows. */
enum class M3ENavBarVariant {
    /** The kit's own floating capsule ([M3EShellNavBar]) with a draggable indicator pill. */
    Floating,

    /**
     * The official Material 3 Expressive bar (`ShortNavigationBar`), with its
     * standard look and behavior.
     */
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
 * @param currentIndex the index of the selected destination.
 * @param destinations the destinations, from start to end.
 * @param onDestinationSelected called with the index of the destination the
 *   user picks; pass it back as [currentIndex] to select it. The floating
 *   bar calls it only for a destination other than [currentIndex], the
 *   standard bar for any tap.
 * @param modifier the [Modifier] for the bar.
 * @param variant which bar to show; [M3ENavBarVariant.Floating] by default.
 * @param onPreviewIndexChanged floating bar only: the destination under the
 *   pill while dragging, and `null` when the drag ends.
 * @param floatingStyle floating bar only: its look and switches (see
 *   [M3EShellNavBarStyle]). The standard bar keeps `ShortNavigationBar`'s
 *   defaults, from the theme's colour scheme and type scale.
 */
@Composable
fun M3ENavBar(
    currentIndex: Int,
    destinations: List<M3ENavDestination>,
    onDestinationSelected: (Int) -> Unit,
    modifier: Modifier = Modifier,
    variant: M3ENavBarVariant = M3ENavBarVariant.Floating,
    onPreviewIndexChanged: ((Int?) -> Unit)? = null,
    floatingStyle: M3EShellNavBarStyle = M3EShellNavBarStyle(),
) {
    when (variant) {
        M3ENavBarVariant.Floating -> M3EShellNavBar(
            currentIndex = currentIndex,
            destinations = destinations,
            onDestinationSelected = onDestinationSelected,
            modifier = modifier,
            onPreviewIndexChanged = onPreviewIndexChanged,
            style = floatingStyle,
        )
        M3ENavBarVariant.Standard -> ShortNavigationBar(modifier = modifier) {
            destinations.forEachIndexed { index, destination ->
                val selected = index == currentIndex
                ShortNavigationBarItem(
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
