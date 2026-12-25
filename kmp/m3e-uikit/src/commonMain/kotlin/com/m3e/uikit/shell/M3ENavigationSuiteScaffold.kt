package com.m3e.uikit.shell

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.material3.adaptive.currentWindowAdaptiveInfo
import androidx.compose.material3.adaptive.navigationsuite.NavigationSuiteItem
import androidx.compose.material3.adaptive.navigationsuite.NavigationSuiteScaffold
import androidx.compose.material3.adaptive.navigationsuite.NavigationSuiteScaffoldDefaults
import androidx.compose.material3.adaptive.navigationsuite.NavigationSuiteType
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

/**
 * A page with its navigation, which follows the window's size as Material's
 * `NavigationSuiteScaffold` does: a bar at the bottom of a narrow window,
 * and a navigation rail beside the content of a wide one.
 *
 * Which navigation shows is [navigationSuiteType], by default Material's
 * choice for the window (`NavigationSuiteScaffoldDefaults.navigationSuiteType`):
 * a short navigation bar under 600dp wide, a bar with its labels beside the
 * icons where the window is wide but short (or a foldable half open), and
 * the collapsed wide navigation rail otherwise.
 *
 * With [M3ENavBarVariant.Standard] it is Material's `NavigationSuiteScaffold`
 * itself. With [M3ENavBarVariant.Floating], the kit's floating bar
 * ([M3EShellNavBar]) stands in for Material's bars: it floats over [content],
 * 16dp above the navigation bar inset, so leave room for it at the bottom of
 * the page. Material's rail is used in both.
 *
 * @param currentIndex the index of the selected destination.
 * @param destinations the destinations, from start to end.
 * @param onDestinationSelected called with the index of the destination the
 *   user picks; pass it back as [currentIndex] to select it. The floating
 *   bar calls it only for a destination other than [currentIndex];
 *   Material's bars and rail for any tap.
 * @param modifier the [Modifier] for the page.
 * @param variant the bar for a narrow window: the kit's floating bar (the
 *   default) or Material's.
 * @param navigationSuiteType which navigation to show; Material's choice
 *   for the current window by default.
 * @param floatingStyle the floating bar's look and switches (see
 *   [M3EShellNavBarStyle]).
 * @param content the page.
 */
@Composable
fun M3ENavigationSuiteScaffold(
    currentIndex: Int,
    destinations: List<M3ENavDestination>,
    onDestinationSelected: (Int) -> Unit,
    modifier: Modifier = Modifier,
    variant: M3ENavBarVariant = M3ENavBarVariant.Floating,
    navigationSuiteType: NavigationSuiteType =
        NavigationSuiteScaffoldDefaults.navigationSuiteType(currentWindowAdaptiveInfo()),
    floatingStyle: M3EShellNavBarStyle = M3EShellNavBarStyle(),
    content: @Composable () -> Unit,
) {
    val isBar = navigationSuiteType == NavigationSuiteType.ShortNavigationBarCompact ||
        navigationSuiteType == NavigationSuiteType.ShortNavigationBarMedium
    val floating = variant == M3ENavBarVariant.Floating && isBar
    // Always Material's scaffold, so the page keeps its place (and its
    // state) as the window changes the navigation: with the floating bar it
    // shows no navigation of its own, and the bar floats over the page.
    NavigationSuiteScaffold(
        navigationItems = {
            if (!floating) {
                destinations.forEachIndexed { index, destination ->
                    val selected = index == currentIndex
                    NavigationSuiteItem(
                        selected = selected,
                        onClick = { onDestinationSelected(index) },
                        icon = {
                            Icon(
                                imageVector = if (selected) destination.selectedIcon else destination.icon,
                                contentDescription = null, // the label names it
                            )
                        },
                        label = { Text(destination.label) },
                        navigationSuiteType = navigationSuiteType,
                    )
                }
            }
        },
        modifier = modifier,
        navigationSuiteType = if (floating) NavigationSuiteType.None else navigationSuiteType,
    ) {
        Box(Modifier.fillMaxSize()) {
            content()
            if (floating) {
                M3EShellNavBar(
                    currentIndex = currentIndex,
                    destinations = destinations,
                    onDestinationSelected = onDestinationSelected,
                    modifier = Modifier
                        .align(Alignment.BottomCenter)
                        .navigationBarsPadding()
                        .padding(start = 16.dp, end = 16.dp, bottom = 16.dp),
                    style = floatingStyle,
                )
            }
        }
    }
}
