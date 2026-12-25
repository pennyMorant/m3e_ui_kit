package com.m3e.uikit.ui

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.size
import androidx.compose.material3.Text
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.click
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.m3e.uikit.shell.LocalM3ETabActive
import com.m3e.uikit.shell.M3ESpringSlideTabStack
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/**
 * The fixes to the tab stack: no flash of the new tab on a switch's first
 * frame (K1), hidden tabs paused (K8), the slide mirrored right to left
 * (KM5), the tab sliding out taking the touches on it (SH4), and a change
 * of `tabCount` starting over.
 */
@OptIn(ExperimentalTestApi::class)
class M3ESpringSlideTabStackUiTest : UiTest() {

    private val stackWidth = 300.dp

    /** The left edge of tab [index], in root pixels, as drawn (no clipping). */
    private fun ComposeUiTest.tabX(index: Int): Float =
        onNodeWithTag("tab$index", useUnmergedTree = true).fetchSemanticsNode().positionInRoot.x

    private fun ComposeUiTest.widthPx(): Float = with(density) { stackWidth.toPx() }

    /** With the clock stopped: lets a state change reach the recomposer, then runs one frame. */
    private fun ComposeUiTest.nextFrame() {
        waitForIdle()
        mainClock.advanceTimeByFrame()
    }

    /**
     * Switches 0 -> [to] with the clock stopped. Returns tab [to]'s x on the
     * switch's first frame and two frames later, tab 0's x then, and the
     * stack's width.
     */
    private fun switchPositions(direction: LayoutDirection, to: Int): List<Float> {
        val xs = mutableListOf<Float>()
        runComposeUiTest {
            var index by mutableIntStateOf(0)
            setContent {
                M3ETheme(useDynamicColor = false) {
                    CompositionLocalProvider(LocalLayoutDirection provides direction) {
                        Box(Modifier.size(stackWidth, 200.dp)) {
                            M3ESpringSlideTabStack(currentIndex = index, tabCount = 3) { i ->
                                Box(Modifier.fillMaxSize().testTag("tab$i"))
                            }
                        }
                    }
                }
            }
            waitForIdle()
            mainClock.autoAdvance = false
            index = to
            nextFrame()
            xs += tabX(to)
            // The tab sliding out is still drawn where it was.
            assertEquals(0f, tabX(0), 0.5f)
            nextFrame()
            nextFrame()
            xs += tabX(to)
            xs += tabX(0)
            xs += widthPx()
        }
        return xs
    }

    @Test
    fun firstFrameOfASwitchShowsTheNewTabOffScreen() {
        // K1: the new tab must not show at rest (x = 0) before it slides in.
        val (first, later, outgoing, width) = switchPositions(LayoutDirection.Ltr, to = 1)
        assertEquals(width, first, 0.5f, "a later tab starts one width to the right")
        assertTrue(later > 0f && later < width, "then slides in from the right: $later")
        assertTrue(outgoing < 0f, "while the old tab slides out to the left: $outgoing")
    }

    @Test
    fun rightToLeftLayoutsSlideTheOtherWay() {
        // KM5: later tabs come in from the end side, the left in RTL.
        val (first, later, outgoing, width) = switchPositions(LayoutDirection.Rtl, to = 2)
        assertEquals(-width, first, 0.5f, "a later tab starts one width to the left")
        assertTrue(later < 0f && later > -width, "then slides in from the left: $later")
        assertTrue(outgoing > 0f, "while the old tab slides out to the right: $outgoing")
    }

    @Test
    fun hiddenTabsAreNotActive() = runComposeUiTest {
        // K8: tabs that stay composed but hidden pause their animations.
        val active = mutableStateMapOf<Int, Boolean>()
        var index by mutableIntStateOf(0)
        setContent {
            M3ETheme(useDynamicColor = false) {
                M3ESpringSlideTabStack(currentIndex = index, tabCount = 3) { i ->
                    val isActive = LocalM3ETabActive.current
                    SideEffect { active[i] = isActive }
                }
            }
        }
        waitForIdle()
        assertEquals(mapOf(0 to true), active.toMap())
        index = 1
        waitForIdle()
        assertEquals(mapOf(0 to false, 1 to true), active.toMap())
        index = 0
        waitForIdle()
        assertEquals(mapOf(0 to true, 1 to false), active.toMap())
    }

    @Test
    fun theTabSlidingOutTakesTheTouchesOnIt() = runComposeUiTest {
        // SH4: during a switch, a touch on the outgoing tab reaches neither
        // what it shows nor what lies under the stack.
        val tabClicks = mutableStateMapOf<Int, Int>()
        var behindClicks = 0
        var index by mutableIntStateOf(0)
        setContent {
            M3ETheme(useDynamicColor = false) {
                Box(Modifier.size(stackWidth, 200.dp).testTag("stack")) {
                    Box(Modifier.fillMaxSize().clickable { behindClicks++ })
                    M3ESpringSlideTabStack(currentIndex = index, tabCount = 2) { i ->
                        // The start half of each tab is a button; the end half is not.
                        Box(Modifier.fillMaxSize().testTag("tab$i")) {
                            Box(
                                Modifier.fillMaxWidth(0.5f).fillMaxHeight()
                                    .clickable { tabClicks[i] = (tabClicks[i] ?: 0) + 1 },
                            )
                        }
                    }
                }
            }
        }
        waitForIdle()
        val width = widthPx()
        // At rest: the current tab's button works, the rest of it lets touches through.
        onNodeWithTag("stack").performTouchInput { click(Offset(width * 0.25f, centerY)) }
        onNodeWithTag("stack").performTouchInput { click(Offset(width * 0.75f, centerY)) }
        waitForIdle()
        assertEquals(mapOf(0 to 1), tabClicks.toMap())
        assertEquals(1, behindClicks)

        mainClock.autoAdvance = false
        index = 1
        // The switch's first frame, the spring's start, then one step in.
        repeat(3) { nextFrame() }
        val outgoing = tabX(0)
        val incoming = tabX(1)
        assertTrue(outgoing < 0f && incoming > outgoing + width * 0.8f, "mid-switch: $outgoing, $incoming")
        // On the outgoing tab's button, then on its plain half.
        onNodeWithTag("stack").performTouchInput { click(Offset(outgoing + width * 0.25f, centerY)) }
        onNodeWithTag("stack").performTouchInput { click(Offset(outgoing + width * 0.75f, centerY)) }
        mainClock.autoAdvance = true
        waitForIdle()
        assertEquals(mapOf(0 to 1), tabClicks.toMap(), "the outgoing tab's button took no click")
        assertEquals(1, behindClicks, "nothing under the stack got the touches")

        // Settled: the new tab's button works.
        onNodeWithTag("stack").performTouchInput { click(Offset(width * 0.25f, centerY)) }
        waitForIdle()
        assertEquals(mapOf(0 to 1, 1 to 1), tabClicks.toMap())
    }

    @Test
    fun aChangeOfTabCountStartsOver() = runComposeUiTest {
        val composed = mutableStateMapOf<Int, Boolean>()
        var count by mutableIntStateOf(3)
        var index by mutableIntStateOf(0)
        setContent {
            M3ETheme(useDynamicColor = false) {
                Box(Modifier.size(stackWidth, 200.dp)) {
                    M3ESpringSlideTabStack(currentIndex = index, tabCount = count) { i ->
                        var saved by rememberSaveable { mutableIntStateOf(0) }
                        var plain by remember { mutableIntStateOf(0) }
                        DisposableEffect(Unit) {
                            composed[i] = true
                            onDispose { composed.remove(i) }
                        }
                        Text(
                            "saved $saved plain $plain",
                            Modifier.fillMaxSize().testTag("tab$i").clickable {
                                saved++
                                plain++
                            },
                        )
                    }
                }
            }
        }
        waitForIdle()
        onNodeWithTag("tab0").performClick()
        onNodeWithTag("tab0").performClick()
        index = 1
        waitForIdle()
        onNodeWithTag("tab1").performClick()
        waitForIdle()
        assertEquals(setOf(0, 1), composed.keys.toSet())

        // A new count: only the current tab stays composed, with its state.
        count = 4
        waitForIdle()
        assertEquals(setOf(1), composed.keys.toSet())
        assertEquals("saved 1 plain 1", tabText(1))

        // A dropped tab gets back its saveable state, not its plain one.
        index = 0
        waitForIdle()
        assertEquals("saved 2 plain 0", tabText(0))

        // A new count and a new index at once: the new tab shows at rest, no slide.
        mainClock.autoAdvance = false
        count = 5
        index = 2
        nextFrame()
        assertEquals(0f, tabX(2), 0.5f)
    }

    private fun ComposeUiTest.tabText(index: Int): String =
        onNodeWithTag("tab$index", useUnmergedTree = true).fetchSemanticsNode()
            .config[SemanticsProperties.Text]
            .joinToString { it.text }
}
