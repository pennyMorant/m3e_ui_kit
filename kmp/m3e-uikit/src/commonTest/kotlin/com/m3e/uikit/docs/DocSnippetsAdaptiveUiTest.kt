package com.m3e.uikit.docs

import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.BarChart
import androidx.compose.material.icons.outlined.Home
import androidx.compose.runtime.Composable
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.click
import androidx.compose.ui.test.getUnclippedBoundsInRoot
import androidx.compose.ui.test.hasAnyAncestor
import androidx.compose.ui.test.hasContentDescription
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.onAllNodesWithContentDescription
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.swipeLeft
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.m3e.uikit.shell.M3ENavDestination
import com.m3e.uikit.theme.M3ETheme
import com.m3e.uikit.ui.UiTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/** Renders each example of DocSnippetsAdaptive.kt and works it once. */
@OptIn(ExperimentalTestApi::class)
class DocSnippetsAdaptiveUiTest : UiTest() {

    private fun ComposeUiTest.show(content: @Composable () -> Unit) {
        setContent { M3ETheme(useDynamicColor = false) { content() } }
        waitForIdle()
    }

    private val inRail = hasAnyAncestor(SemanticsMatcher.keyIsDefined(SemanticsProperties.SelectableGroup))

    /** The width of the (non-modal) rail: its group of items. */
    private fun ComposeUiTest.railWidth(): Dp = with(density) {
        onNode(SemanticsMatcher.keyIsDefined(SemanticsProperties.SelectableGroup))
            .fetchSemanticsNode().size.width.toDp()
    }

    /** The page beside the rail, showing the selected destination's [label]. */
    private fun ComposeUiTest.page(label: String) = onNode(hasText(label) and !inRail)

    private fun ComposeUiTest.count(text: String) = onAllNodesWithText(text).fetchSemanticsNodes().size

    private fun ComposeUiTest.railIsOpen() =
        onAllNodesWithContentDescription("Close rail").fetchSemanticsNodes().isNotEmpty()

    @Test
    fun navigationSuite() = runComposeUiTest {
        val destinations = listOf(
            M3ENavDestination("Home", Icons.Outlined.Home),
            M3ENavDestination("Stats", Icons.Outlined.BarChart),
        )
        setContent { M3ETheme(useDynamicColor = false) { NavigationSuiteSnippet(destinations) } }
        // The page's text, not an item's: items are tabs. The test window
        // decides between the floating bar (items named by their content
        // description) and Material's rail (items showing their label).
        fun page(label: String) = onNode(hasText(label) and SemanticsMatcher.keyNotDefined(SemanticsProperties.Role))
        fun tab(label: String) = onNode(
            SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Tab)
                .and(hasText(label).or(hasContentDescription(label))),
        )
        page("Home").assertExists()
        tab("Stats").performClick()
        waitForIdle()
        page("Stats").assertExists()
        tab("Stats").assertIsSelected()
    }

    @Test
    fun wideNavigationRail() = runComposeUiTest {
        show { WideNavigationRailSnippet() }
        assertEquals(96f, railWidth().value, 0.5f)
        page("Home").assertExists()

        onNodeWithContentDescription("Expand rail").performClick()
        waitForIdle()
        assertTrue(railWidth() >= 220.dp, "expanded: ${railWidth()}")
        onNodeWithContentDescription("Collapse rail").assertExists()

        onNodeWithText("Search").performClick()
        waitForIdle()
        onNode(hasText("Search") and inRail).assertIsSelected()
        page("Search").assertExists()

        onNodeWithContentDescription("Collapse rail").performClick()
        waitForIdle()
        assertEquals(96f, railWidth().value, 0.5f)
    }

    @Test
    fun modalWideNavigationRail() = runComposeUiTest {
        show { ModalWideNavigationRailSnippet() }
        val pageLeft = page("Home").getUnclippedBoundsInRoot().left
        assertTrue(!railIsOpen())

        onNodeWithContentDescription("Expand rail").performClick()
        waitForIdle()
        assertTrue(railIsOpen(), "the scrim is up")
        // The page stays where it was.
        assertEquals(pageLeft, page("Home").getUnclippedBoundsInRoot().left)

        // A tap on the scrim, beside the rail, collapses it.
        onNodeWithContentDescription("Close rail").performTouchInput { click(Offset(width - 4f, centerY)) }
        waitForIdle()
        assertTrue(!railIsOpen(), "collapsed by the scrim")

        // Choosing a destination selects it and collapses the rail.
        onNodeWithContentDescription("Expand rail").performClick()
        waitForIdle()
        onNodeWithText("Settings").performClick()
        waitForIdle()
        assertTrue(!railIsOpen(), "collapsed by the choice")
        page("Settings").assertExists()
        onNode(hasText("Settings") and inRail).assertIsSelected()
    }

    @Test
    fun dismissibleModalWideNavigationRail() = runComposeUiTest {
        show { DismissibleModalWideNavigationRailSnippet() }
        // Collapsed, there is no rail: the app bar's title and the page.
        assertEquals(0, count("Search"))
        assertEquals(2, count("Home"))

        onNodeWithContentDescription("Open navigation").performClick()
        waitForIdle()
        assertEquals(1, count("Search"))

        // Swiped towards its edge, it slides out and collapses.
        onNodeWithText("Search").performTouchInput { swipeLeft() }
        waitForIdle()
        assertEquals(0, count("Search"))

        onNodeWithContentDescription("Open navigation").performClick()
        waitForIdle()
        onNodeWithText("Settings").performClick()
        waitForIdle()
        assertEquals(0, count("Search"))
        // The app bar's title and the page.
        assertEquals(2, count("Settings"))
    }
}
