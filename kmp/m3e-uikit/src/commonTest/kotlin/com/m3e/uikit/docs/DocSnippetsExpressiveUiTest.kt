package com.m3e.uikit.docs

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.wrapContentWidth
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.semantics.ProgressBarRangeInfo
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.SemanticsNodeInteraction
import androidx.compose.ui.test.assertCountEquals
import androidx.compose.ui.test.assertHeightIsEqualTo
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertIsNotDisplayed
import androidx.compose.ui.test.assertIsOff
import androidx.compose.ui.test.assertIsOn
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.assertRangeInfoEquals
import androidx.compose.ui.test.assertWidthIsEqualTo
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.getUnclippedBoundsInRoot
import androidx.compose.ui.test.hasAnyAncestor
import androidx.compose.ui.test.hasAnyDescendant
import androidx.compose.ui.test.hasContentDescription
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.isPopup
import androidx.compose.ui.test.onAllNodesWithContentDescription
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performSemanticsAction
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.swipe
import androidx.compose.ui.test.swipeDown
import androidx.compose.ui.test.swipeLeft
import androidx.compose.ui.test.swipeUp
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.width
import com.m3e.uikit.theme.M3ETheme
import com.m3e.uikit.ui.UiTest
import com.m3e.uikit.ui.get
import com.m3e.uikit.ui.isNear
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/** Renders each example of DocSnippetsExpressive.kt and works it once. */
@OptIn(ExperimentalTestApi::class)
class DocSnippetsExpressiveUiTest : UiTest() {

    private fun ComposeUiTest.show(content: @Composable () -> Unit) {
        setContent { M3ETheme(useDynamicColor = false) { content() } }
        waitForIdle()
    }

    private fun ComposeUiTest.px(dp: Dp): Float = with(density) { dp.toPx() }

    /** The vertically scrolling list or page. */
    private fun ComposeUiTest.scrollingContent() =
        onNode(SemanticsMatcher.keyIsDefined(SemanticsProperties.VerticalScrollAxisRange))

    private fun SemanticsNodeInteraction.isShown(): Boolean = fetchSemanticsNode().layoutInfo.isPlaced

    /** Whether any node with this content description is placed on screen. */
    private fun ComposeUiTest.anyShownWithDescription(label: String): Boolean =
        onAllNodesWithContentDescription(label).fetchSemanticsNodes().any { it.layoutInfo.isPlaced }

    /** A menu item: the [label] in a popup. */
    private fun ComposeUiTest.menuItem(label: String) = onNode(hasText(label) and hasAnyAncestor(isPopup()))

    private fun ComposeUiTest.progressOf(label: String): ProgressBarRangeInfo =
        onNodeWithContentDescription(label).fetchSemanticsNode().config[SemanticsProperties.ProgressBarRangeInfo]

    /**
     * The height of the top app bar showing [title]: the smallest traversal group as wide
     * as the window that holds the title (the Scaffold is one too).
     */
    private fun ComposeUiTest.barHeight(title: String): Dp {
        val windowWidth = onRoot().fetchSemanticsNode().size.width
        val groups = onAllNodes(
            SemanticsMatcher.expectValue(SemanticsProperties.IsTraversalGroup, true) and
                hasAnyDescendant(hasText(title)),
        ).fetchSemanticsNodes().filter { it.size.width == windowWidth }
        return with(density) { groups.minOf { it.size.height }.toDp() }
    }

    private fun assertDp(expected: Dp, actual: Dp, message: String? = null) =
        assertEquals(expected.value, actual.value, 0.5f, message)

    // ------------------------------------------------------------- buttons

    @Test
    fun toggleButton() = runComposeUiTest {
        show { ToggleButtonSnippet() }
        onNodeWithText("Starred").assertIsOff().performClick()
        onNodeWithText("Starred").assertIsOn()
        onNodeWithText("Starred").performClick()
        onNodeWithText("Starred").assertIsOff()
    }

    @Test
    fun radioButton() = runComposeUiTest {
        show { RadioButtonSnippet() }
        onNodeWithText("Monthly").assertIsSelected()
        onNodeWithText("Yearly").performClick()
        onNodeWithText("Yearly").assertIsSelected()
    }

    @Test
    fun swipeToDismiss() = runComposeUiTest {
        show { SwipeToDismissSnippet() }
        onNodeWithText("Lunch").performTouchInput { swipeLeft(startX = right, endX = left - 400f) }
        waitForIdle()
        onNodeWithText("Lunch").assertDoesNotExist()
        onNodeWithText("Taxi").assertIsDisplayed()
    }

    @Test
    fun slider() = runComposeUiTest {
        show { SliderSnippet() }
        val sliders = onAllNodes(SemanticsMatcher.keyIsDefined(SemanticsActions.SetProgress))
        sliders.assertCountEquals(2)
        sliders[0].performSemanticsAction(SemanticsActions.SetProgress) { it(0.5f) }
        waitForIdle()
        sliders[0].assertRangeInfoEquals(ProgressBarRangeInfo(0.5f, -1f..1f, 0))
    }

    @Test
    fun richTooltip() = runComposeUiTest {
        var opened = 0
        show { RichTooltipSnippet(onLearnMore = { opened++ }) }
        onNodeWithContentDescription("About").performClick()
        waitForIdle()
        onNodeWithText("Learn more").performClick()
        waitForIdle()
        assertEquals(1, opened)
        onNodeWithText("Budget left").assertDoesNotExist()
    }

    @Test
    fun bottomSheetScaffold() = runComposeUiTest {
        show { BottomSheetScaffoldSnippet(List(30) { "Track ${it + 1}" }) }
        val before = onNodeWithText("Track 1").getUnclippedBoundsInRoot().top
        onNodeWithText("Show the queue").performClick()
        waitForIdle()
        assertTrue(onNodeWithText("Track 1").getUnclippedBoundsInRoot().top < before)
    }

    @Test
    fun tabs() = runComposeUiTest {
        show { TabsSnippet() }
        onNodeWithText("Income").performClick()
        waitForIdle()
        onNodeWithText("Income").assertIsSelected()
        onNodeWithText("No income").assertIsDisplayed()
    }

    @Test
    fun pullToRefresh() = runComposeUiTest {
        var reloads = 0
        show { PullToRefreshSnippet(listOf("Coffee", "Lunch"), reload = { reloads++ }) }
        onRoot().performTouchInput { swipeDown(startY = 20f, endY = height - 20f) }
        waitForIdle()
        assertEquals(1, reloads)
    }

    @Test
    fun dropdownMenu() = runComposeUiTest {
        var shared = 0
        show { DropdownMenuSnippet(onShare = { shared++ }) }
        onNodeWithContentDescription("More").performClick()
        onNodeWithText("Show totals").performClick()
        onNodeWithText("Amount").performClick()
        waitForIdle()
        onNodeWithText("Share").assertDoesNotExist()
        onNodeWithContentDescription("More").performClick()
        onNodeWithText("Share").performClick()
        waitForIdle()
        assertEquals(1, shared)
    }

    @Test
    fun buttonGroup() = runComposeUiTest {
        val done = mutableListOf<String>()
        show {
            // 400dp, wider than a phone test window: room for all three.
            Box(Modifier.wrapContentWidth(Alignment.Start, unbounded = true).width(400.dp)) {
                ButtonGroupSnippet(copy = { done += "copy" }, paste = { done += "paste" }, share = { done += "share" })
            }
        }
        onNodeWithText("Paste").performClick()
        onNodeWithText("Share").performClick()
        onNodeWithText("Copy").performClick()
        assertEquals(listOf("paste", "share", "copy"), done)
        assertTrue(!anyShownWithDescription("More options"), "everything fits: no overflow button")
    }

    @Test
    fun buttonGroupOverflow() = runComposeUiTest {
        val done = mutableListOf<String>()
        show {
            Box(Modifier.width(200.dp)) {
                ButtonGroupSnippet(copy = { done += "copy" }, paste = { done += "paste" }, share = { done += "share" })
            }
        }
        assertTrue(!onNodeWithText("Share").isShown(), "Share does not fit in 200dp")
        onNodeWithContentDescription("More options").performClick()
        waitForIdle()
        menuItem("Share").performClick()
        waitForIdle()
        assertEquals(listOf("share"), done)
        menuItem("Share").assertDoesNotExist()
    }

    @Test
    fun connectedButtonGroup() = runComposeUiTest {
        show { ConnectedButtonGroupSnippet() }
        val radio = SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.RadioButton)
        assertEquals(3, onAllNodes(radio).fetchSemanticsNodes().size)
        onNodeWithText("Day").assertIsOn()
        onNodeWithText("Month").assertIsOff().performClick()
        onNodeWithText("Month").assertIsOn()
        onNodeWithText("Day").assertIsOff()
        onNodeWithText("Week").assertIsOff()
        // Pressed again, the selected one stays selected.
        onNodeWithText("Month").performClick()
        onNodeWithText("Month").assertIsOn()
    }

    // -------------------------------------------------------- split button

    @Test
    fun splitButton() = runComposeUiTest {
        val calls = mutableListOf<String>()
        show {
            SplitButtonSnippet(
                onSend = { calls += "send" },
                onSchedule = { calls += "schedule" },
                onSaveDraft = { calls += "draft" },
            )
        }
        onNodeWithText("Send").performClick()
        assertEquals(listOf("send"), calls)

        // The trailing button opens the menu and is checked while it is open.
        val trailing = onNodeWithContentDescription("More send options")
        trailing.assertIsOff().performClick()
        waitForIdle()
        trailing.assertIsOn()
        onNodeWithText("Schedule send").performClick()
        waitForIdle()
        assertEquals(listOf("send", "schedule"), calls)
        onNodeWithText("Save draft").assertDoesNotExist()
        trailing.assertIsOff()

        // Pressed again while open, it closes the menu.
        trailing.performClick()
        waitForIdle()
        onNodeWithText("Save draft").assertExists()
        trailing.performClick()
        waitForIdle()
        onNodeWithText("Save draft").assertDoesNotExist()
        trailing.assertIsOff()
    }

    @Test
    fun splitButtonSizes() = runComposeUiTest {
        var shared = 0
        show { SplitButtonSizesSnippet(onShare = { shared++ }) }
        onNodeWithText("Share").assertHeightIsEqualTo(56.dp)
        val trailing = onNodeWithContentDescription("Share options")
        trailing.assertHeightIsEqualTo(56.dp)
        onNodeWithText("Share").performClick()
        assertEquals(1, shared)
        trailing.assertIsOff().performClick()
        waitForIdle()
        trailing.assertIsOn()
    }

    // --------------------------------------------------- floating toolbars

    @Test
    fun floatingToolbar() = runComposeUiTest {
        val calls = mutableListOf<String>()
        show {
            FloatingToolbarSnippet(
                onUndo = { calls += "undo" },
                onFormat = { calls += "bold" },
                onShare = { calls += "share" },
            )
        }
        onNodeWithContentDescription("Undo").performClick()
        onNodeWithContentDescription("Bold").performClick()
        onNodeWithContentDescription("Share").performClick()
        assertEquals(listOf("undo", "bold", "share"), calls)

        // Pulling the list up hides the toolbar below the window's edge.
        val shown = onNodeWithContentDescription("Bold").getUnclippedBoundsInRoot()
        val windowHeight = onRoot().getUnclippedBoundsInRoot().bottom
        scrollingContent().performTouchInput { swipeUp() }
        waitForIdle()
        val hidden = onNodeWithContentDescription("Bold").getUnclippedBoundsInRoot()
        assertTrue(hidden.top >= windowHeight, "hidden: $hidden, window bottom $windowHeight")

        // Pulling it down brings the toolbar back.
        scrollingContent().performTouchInput { swipeDown() }
        waitForIdle()
        assertEquals(shown, onNodeWithContentDescription("Bold").getUnclippedBoundsInRoot())
    }

    @Test
    fun floatingToolbarWithFab() = runComposeUiTest {
        val calls = mutableListOf<String>()
        show { FloatingToolbarFabSnippet(onCompose = { calls += "compose" }, onArchive = { calls += "archive" }) }
        val fab = onNodeWithContentDescription("Compose")
        fab.assertWidthIsEqualTo(56.dp).assertHeightIsEqualTo(56.dp)
        onNodeWithContentDescription("Archive").performClick()
        fab.performClick()
        assertEquals(listOf("archive", "compose"), calls)

        // Scrolling down collapses the toolbar into its larger button.
        scrollingContent().performTouchInput { swipeUp() }
        waitForIdle()
        fab.assertWidthIsEqualTo(80.dp).assertHeightIsEqualTo(80.dp)
        onNodeWithContentDescription("Archive").assertIsNotDisplayed()

        // Scrolling back up expands it.
        scrollingContent().performTouchInput { swipeDown() }
        waitForIdle()
        fab.assertWidthIsEqualTo(56.dp)
        onNodeWithContentDescription("Archive").performClick()
        assertEquals(listOf("archive", "compose", "archive"), calls)
    }

    // ---------------------------------------------------------- drag handle

    @Test
    fun verticalDragHandle() = runComposeUiTest {
        show { VerticalDragHandleSnippet() }
        val window = onRoot().getUnclippedBoundsInRoot().width
        fun listWidth() = onNodeWithText("Inbox").getUnclippedBoundsInRoot().width
        assertDp(window / 2, listWidth())

        // Dragging the handle moves the split with it, past the touch slop.
        val handle = onNodeWithContentDescription("Resize panes")
        handle.performTouchInput {
            down(center)
            moveBy(Offset(viewConfiguration.touchSlop + 40.dp.toPx(), 0f))
            up()
        }
        waitForIdle()
        assertDp(window / 2 + 40.dp, listWidth())

        // A screen reader moves it by steps.
        val split = listWidth() / window
        handle.performSemanticsAction(SemanticsActions.OnClick)
        waitForIdle()
        assertDp(window * (if (split < 0.65f) split + 0.15f else 0.35f), listWidth())
    }

    // ------------------------------------------------------- wavy progress

    @Test
    fun wavyProgressLinear() = runComposeUiTest {
        var downloaded by mutableStateOf<Float?>(null)
        show { LinearWavyProgressSnippet(downloaded) }
        assertEquals(ProgressBarRangeInfo.Indeterminate, progressOf("Downloading"))

        downloaded = 0.2f
        waitForIdle()
        assertEquals(0.2f, progressOf("Downloading").current, 0.001f)

        // A step eases over ProgressAnimationSpec's 500ms, linearly.
        mainClock.autoAdvance = false
        downloaded = 0.6f
        waitForIdle()
        mainClock.advanceTimeBy(250)
        val halfway = progressOf("Downloading").current
        assertTrue(halfway in 0.3f..0.5f, "halfway: $halfway")
        mainClock.advanceTimeBy(500)
        assertEquals(0.6f, progressOf("Downloading").current, 0.001f)
    }

    @Test
    fun wavyProgressCircular() = runComposeUiTest {
        var synced by mutableStateOf<Float?>(null)
        show { CircularWavyProgressSnippet(synced) }
        assertEquals(ProgressBarRangeInfo.Indeterminate, progressOf("Syncing"))
        onNodeWithContentDescription("Syncing").assertWidthIsEqualTo(48.dp).assertHeightIsEqualTo(48.dp)

        synced = 0.75f
        waitForIdle()
        assertEquals(ProgressBarRangeInfo(0.75f, 0f..1f), progressOf("Syncing"))
    }

    // ------------------------------------------------------------- app bars

    @Test
    fun topAppBarSubtitle() = runComposeUiTest {
        var back = 0
        var search = 0
        var colors = Color.Unspecified to Color.Unspecified
        setContent {
            M3ETheme(useDynamicColor = false) {
                colors = MaterialTheme.colorScheme.surface to MaterialTheme.colorScheme.surfaceContainer
                TopAppBarSubtitleSnippet(onBack = { back++ }, onSearch = { search++ })
            }
        }
        waitForIdle()
        onNodeWithText("3 unread").assertExists()
        assertDp(64.dp, barHeight("Inbox"))
        val window = onRoot().getUnclippedBoundsInRoot()
        val title = onNodeWithText("Inbox").getUnclippedBoundsInRoot()
        assertDp(window.width / 2, (title.left + title.right) / 2, "the title is centred")
        onNodeWithContentDescription("Back").performClick()
        onNodeWithContentDescription("Search").performClick()
        assertEquals(1 to 1, back to search)

        // Above the list's top, the bar is the page's surface; over the
        // scrolled list, surfaceContainer.
        fun barColor() = onRoot().captureToImage().toPixelMap()[px(window.width * 0.7f), px(4.dp)]
        assertTrue(barColor().isNear(colors.first), "at rest: ${barColor()}")
        scrollingContent().performTouchInput { swipeUp() }
        waitForIdle()
        assertTrue(barColor().isNear(colors.second), "scrolled: ${barColor()}")
    }

    @Test
    fun mediumFlexibleTopAppBar() = runComposeUiTest {
        var back = 0
        show { MediumFlexibleTopAppBarSnippet(onBack = { back++ }) }
        assertDp(136.dp, barHeight("Inbox"))
        scrollingContent().performTouchInput { swipeUp() }
        waitForIdle()
        assertDp(64.dp, barHeight("Inbox"))
        onNodeWithContentDescription("Back").performClick()
        assertEquals(1, back)
    }

    @Test
    fun largeFlexibleTopAppBar() = runComposeUiTest {
        show { LargeFlexibleTopAppBarSnippet() }
        assertDp(152.dp, barHeight("Photos"))
        val page = scrollingContent()
        page.performTouchInput { swipeUp() }
        waitForIdle()
        assertDp(64.dp, barHeight("Photos"))

        // enterAlways: a short pull down brings it back, snapping open, while
        // the page stays scrolled.
        page.performTouchInput {
            swipe(center, center + Offset(0f, 80.dp.toPx()), durationMillis = 400)
        }
        waitForIdle()
        assertDp(152.dp, barHeight("Photos"))
        val scrolled = page.fetchSemanticsNode().config[SemanticsProperties.VerticalScrollAxisRange].value()
        assertTrue(scrolled > 0f, "the page is still scrolled: $scrolled")
    }

    @Test
    fun appBarRow() = runComposeUiTest {
        val calls = mutableListOf<String>()
        show {
            AppBarRowSnippet(
                onEdit = { calls += "edit" },
                onShare = { calls += "share" },
                onDelete = { calls += "delete" },
            )
        }
        onNodeWithContentDescription("Edit").performClick()
        onNodeWithContentDescription("Star").assertIsOff().performClick()
        waitForIdle()
        onNodeWithContentDescription("Star").assertIsOn()
        assertTrue(!anyShownWithDescription("Share"), "Share is in the menu")
        assertTrue(!anyShownWithDescription("Delete"), "Delete is in the menu")

        onNodeWithContentDescription("More options").performClick()
        waitForIdle()
        menuItem("Delete").performClick()
        waitForIdle()
        assertEquals(listOf("edit", "delete"), calls)
        menuItem("Share").assertDoesNotExist()
    }

    @Test
    fun appBarColumn() = runComposeUiTest {
        val calls = mutableListOf<String>()
        show {
            AppBarColumnSnippet(
                onZoomIn = { calls += "in" },
                onZoomOut = { calls += "out" },
                onLayers = { calls += "layers" },
            )
        }
        // 120dp: room for the overflow button and one item.
        onNodeWithContentDescription("Zoom in").performClick()
        assertTrue(!anyShownWithDescription("Zoom out"), "Zoom out is in the menu")
        onNodeWithContentDescription("More options").performClick()
        waitForIdle()
        menuItem("Layers").performClick()
        waitForIdle()
        assertEquals(listOf("in", "layers"), calls)
        menuItem("Zoom out").assertDoesNotExist()
    }
}
