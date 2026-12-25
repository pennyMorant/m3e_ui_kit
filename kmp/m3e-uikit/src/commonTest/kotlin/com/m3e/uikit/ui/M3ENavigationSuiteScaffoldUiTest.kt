package com.m3e.uikit.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.BarChart
import androidx.compose.material.icons.rounded.Home
import androidx.compose.material.icons.rounded.Settings
import androidx.compose.material3.Text
import androidx.compose.material3.adaptive.navigationsuite.NavigationSuiteType
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.getBoundsInRoot
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.m3e.uikit.shell.M3ENavBarVariant
import com.m3e.uikit.shell.M3ENavDestination
import com.m3e.uikit.shell.M3ENavigationSuiteScaffold
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

@OptIn(ExperimentalTestApi::class)
class M3ENavigationSuiteScaffoldUiTest : UiTest() {

    private val destinations = listOf(
        M3ENavDestination("Home", Icons.Rounded.Home),
        M3ENavDestination("Stats", Icons.Rounded.BarChart),
        M3ENavDestination("Settings", Icons.Rounded.Settings),
    )

    private val tab = SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Tab)

    private fun ComposeUiTest.show(
        variant: M3ENavBarVariant,
        type: NavigationSuiteType,
        direction: LayoutDirection = LayoutDirection.Ltr,
        onSelected: (Int) -> Unit = {},
    ) {
        setContent {
            var index by mutableIntStateOf(0)
            CompositionLocalProvider(LocalLayoutDirection provides direction) {
                M3ETheme(useDynamicColor = false) {
                    M3ENavigationSuiteScaffold(
                        currentIndex = index,
                        destinations = destinations,
                        onDestinationSelected = {
                            index = it
                            onSelected(it)
                        },
                        variant = variant,
                        navigationSuiteType = type,
                    ) {
                        Box(Modifier.fillMaxSize().testTag("page"))
                    }
                }
            }
        }
    }

    @Test
    fun onANarrowWindowTheFloatingBarFloatsOverThePage() = runComposeUiTest {
        show(M3ENavBarVariant.Floating, NavigationSuiteType.ShortNavigationBarCompact)
        val root = onRoot().getBoundsInRoot()
        val page = onNodeWithTag("page").getBoundsInRoot()
        val home = onNodeWithContentDescription("Home").assert(tab).assertIsSelected().getBoundsInRoot()
        // The page takes the whole window; the bar is over it, 16dp up.
        assertEquals(root, page)
        assertTrue(home.bottom <= root.bottom - 16.dp, "$home in $root")
    }

    @Test
    fun onANarrowWindowMaterialsBarSitsBelowThePage() = runComposeUiTest {
        show(M3ENavBarVariant.Standard, NavigationSuiteType.ShortNavigationBarCompact)
        val page = onNodeWithTag("page").getBoundsInRoot()
        for (label in listOf("Home", "Stats", "Settings")) {
            val item = onNodeWithText(label).assert(tab).getBoundsInRoot()
            assertTrue(item.top >= page.bottom, "$label at $item, page $page")
        }
    }

    @Test
    fun onAWideWindowMaterialsRailSitsBesideThePage() = runComposeUiTest {
        var picked = -1
        show(M3ENavBarVariant.Floating, NavigationSuiteType.WideNavigationRailCollapsed) { picked = it }
        val page = onNodeWithTag("page").getBoundsInRoot()
        for (label in listOf("Home", "Stats", "Settings")) {
            val item = onNodeWithText(label).assert(tab).getBoundsInRoot()
            assertTrue(item.right <= page.left, "$label at $item, page $page")
        }
        onNodeWithText("Settings").performClick()
        assertEquals(2, picked)
        onNodeWithText("Settings").assertIsSelected()
    }

    @Test
    fun theRailIsOnTheStartSide() = runComposeUiTest {
        show(
            M3ENavBarVariant.Floating,
            NavigationSuiteType.WideNavigationRailCollapsed,
            direction = LayoutDirection.Rtl,
        )
        val page = onNodeWithTag("page").getBoundsInRoot()
        val home = onNodeWithText("Home").getBoundsInRoot()
        assertTrue(home.left >= page.right, "Home at $home, page $page")
    }

    @Test
    fun anExpandedRailPutsEachLabelBesideItsIcon() = runComposeUiTest {
        show(M3ENavBarVariant.Standard, NavigationSuiteType.WideNavigationRailExpanded)
        val home = onNodeWithText("Home").getBoundsInRoot()
        val stats = onNodeWithText("Stats").getBoundsInRoot()
        // One item per row: the labels are stacked, and an item is wider
        // than it is tall.
        assertTrue(stats.top >= home.bottom, "$home, $stats")
        assertTrue(home.right - home.left > home.bottom - home.top, "$home")
    }

    @Test
    fun thePageKeepsItsStateAsTheWindowChangesTheNavigation() = runComposeUiTest {
        var type by mutableStateOf(NavigationSuiteType.ShortNavigationBarCompact)
        val pages = mutableListOf<Any>()
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3ENavigationSuiteScaffold(
                    currentIndex = 0,
                    destinations = destinations,
                    onDestinationSelected = {},
                    navigationSuiteType = type,
                ) {
                    val page = remember { Any() }
                    SideEffect { if (pages.lastOrNull() !== page) pages += page }
                    Text("Page")
                }
            }
        }
        for (next in listOf(
            NavigationSuiteType.WideNavigationRailCollapsed,
            NavigationSuiteType.ShortNavigationBarMedium,
            NavigationSuiteType.None,
            NavigationSuiteType.ShortNavigationBarCompact,
        )) {
            type = next
            waitForIdle()
        }
        assertEquals(1, pages.size, "the page was composed anew ${pages.size - 1} times")
    }
}
