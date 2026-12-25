package com.m3e.uikit.docs

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.MenuOpen
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Menu
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.outlined.Home
import androidx.compose.material.icons.outlined.Settings
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.ModalWideNavigationRail
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.WideNavigationRail
import androidx.compose.material3.WideNavigationRailItem
import androidx.compose.material3.WideNavigationRailValue
import androidx.compose.material3.rememberWideNavigationRailState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.unit.dp
import com.m3e.uikit.shell.M3ENavDestination
import com.m3e.uikit.shell.M3ENavigationSuiteScaffold
import kotlinx.coroutines.launch

// Examples for the guide in docs/ on large screens, each between its
// [START name] and [END name]. tools/check_docs.py checks that the guide
// shows them word for word; DocSnippetsAdaptiveUiTest renders each.

@Composable
fun NavigationSuiteSnippet(destinations: List<M3ENavDestination>) {
    // [START navigation_suite]
    var tab by rememberSaveable { mutableIntStateOf(0) }
    // The floating bar on a phone, Material's rail on a tablet or desktop.
    M3ENavigationSuiteScaffold(
        currentIndex = tab,
        destinations = destinations,
        onDestinationSelected = { tab = it },
    ) {
        Text(destinations[tab].label, Modifier.padding(24.dp))
    }
    // [END navigation_suite]
}

// ------------------------------------------------------ wide navigation rail

/** A destination of the wide rail examples. */
private class RailDestination(val label: String, val icon: ImageVector, val selectedIcon: ImageVector)

/** The destinations of the wide rail examples. */
private val destinations = listOf(
    RailDestination("Home", Icons.Outlined.Home, Icons.Filled.Home),
    RailDestination("Search", Icons.Filled.Search, Icons.Filled.Search),
    RailDestination("Settings", Icons.Outlined.Settings, Icons.Filled.Settings),
)

@Composable
fun WideNavigationRailSnippet() {
    // [START wide_navigation_rail]
    val state = rememberWideNavigationRailState()
    val scope = rememberCoroutineScope()
    val expanded = state.targetValue == WideNavigationRailValue.Expanded
    var selected by rememberSaveable { mutableIntStateOf(0) }
    Row {
        WideNavigationRail(
            state = state,
            header = {
                // Centers the button on the collapsed rail.
                IconButton(
                    onClick = { scope.launch { state.toggle() } },
                    modifier = Modifier.padding(start = 24.dp),
                ) {
                    Icon(
                        if (expanded) Icons.AutoMirrored.Filled.MenuOpen else Icons.Filled.Menu,
                        contentDescription = if (expanded) "Collapse rail" else "Expand rail",
                    )
                }
            },
        ) {
            destinations.forEachIndexed { index, destination ->
                WideNavigationRailItem(
                    selected = selected == index,
                    onClick = { selected = index },
                    icon = {
                        Icon(
                            if (selected == index) destination.selectedIcon else destination.icon,
                            contentDescription = null,
                        )
                    },
                    // Below the icon while collapsed, beside it while expanded.
                    label = { Text(destination.label) },
                    railExpanded = expanded,
                )
            }
        }
        Box(Modifier.weight(1f).fillMaxHeight(), contentAlignment = Alignment.Center) {
            Text(destinations[selected].label)
        }
    }
    // [END wide_navigation_rail]
}

@Composable
fun ModalWideNavigationRailSnippet() {
    // [START modal_wide_navigation_rail]
    val state = rememberWideNavigationRailState()
    val scope = rememberCoroutineScope()
    val expanded = state.targetValue == WideNavigationRailValue.Expanded
    var selected by rememberSaveable { mutableIntStateOf(0) }
    Row {
        // Collapsed, it is a rail in the row; expanded, it opens over the
        // screen, above a scrim, and the row doesn't change. A tap on the
        // scrim, Escape or back collapses it.
        ModalWideNavigationRail(
            state = state,
            header = {
                IconButton(
                    onClick = { scope.launch { state.toggle() } },
                    modifier = Modifier.padding(start = 24.dp),
                ) {
                    Icon(
                        if (expanded) Icons.AutoMirrored.Filled.MenuOpen else Icons.Filled.Menu,
                        contentDescription = if (expanded) "Collapse rail" else "Expand rail",
                    )
                }
            },
        ) {
            destinations.forEachIndexed { index, destination ->
                WideNavigationRailItem(
                    selected = selected == index,
                    onClick = {
                        selected = index
                        scope.launch { state.collapse() }
                    },
                    icon = {
                        Icon(
                            if (selected == index) destination.selectedIcon else destination.icon,
                            contentDescription = null,
                        )
                    },
                    label = { Text(destination.label) },
                    railExpanded = expanded,
                )
            }
        }
        Box(Modifier.weight(1f).fillMaxHeight(), contentAlignment = Alignment.Center) {
            Text(destinations[selected].label)
        }
    }
    // [END modal_wide_navigation_rail]
}

@Composable
fun DismissibleModalWideNavigationRailSnippet() {
    // [START dismissible_modal_wide_navigation_rail]
    val state = rememberWideNavigationRailState()
    val scope = rememberCoroutineScope()
    var selected by rememberSaveable { mutableIntStateOf(0) }
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(destinations[selected].label) },
                navigationIcon = {
                    IconButton(onClick = { scope.launch { state.expand() } }) {
                        Icon(Icons.Filled.Menu, contentDescription = "Open navigation")
                    }
                },
            )
        },
    ) { padding ->
        Row(Modifier.padding(padding)) {
            // Offscreen while collapsed: it takes no room, slides in when
            // expanded, and swipes out towards its edge.
            ModalWideNavigationRail(state = state, hideOnCollapse = true) {
                destinations.forEachIndexed { index, destination ->
                    WideNavigationRailItem(
                        selected = selected == index,
                        onClick = {
                            selected = index
                            scope.launch { state.collapse() }
                        },
                        icon = {
                            Icon(
                                if (selected == index) destination.selectedIcon else destination.icon,
                                contentDescription = null,
                            )
                        },
                        label = { Text(destination.label) },
                        // It only ever shows expanded.
                        railExpanded = true,
                    )
                }
            }
            Box(Modifier.weight(1f).fillMaxHeight(), contentAlignment = Alignment.Center) {
                Text(destinations[selected].label)
            }
        }
    }
    // [END dismissible_modal_wide_navigation_rail]
}
