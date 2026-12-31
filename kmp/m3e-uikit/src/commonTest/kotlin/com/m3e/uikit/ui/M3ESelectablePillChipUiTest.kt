package com.m3e.uikit.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Restaurant
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PixelMap
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertHeightIsEqualTo
import androidx.compose.ui.test.assertIsEnabled
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.assertIsNotSelected
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.assertWidthIsEqualTo
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.hasParent
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3ESelectablePillChip
import com.m3e.uikit.platform.M3EHapticStyle
import kotlin.math.abs
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/** The Flutter kit's `M3ESelectablePillChip`, ported (parity round, part 3). */
@OptIn(ExperimentalTestApi::class)
class M3ESelectablePillChipUiTest : UiTest() {

    /** The pill's fill, sampled 6dp in from its start edge, on its middle line. */
    private fun ComposeUiTest.fillOf(tag: String): Color {
        val pixels: PixelMap = onNodeWithTag(tag).captureToImage().toPixelMap()
        return pixels[with(density) { 6.dp.toPx() }, pixels.height / 2f]
    }

    @Test
    fun itIsARadioButtonThatSaysWhetherItIsSelected() = runComposeUiTest {
        showKit {
            Row(Modifier.selectableGroup()) {
                M3ESelectablePillChip(true, {}, "Food")
                M3ESelectablePillChip(false, {}, "Rent")
                M3ESelectablePillChip(false, {}, "Travel", enabled = false)
            }
        }
        val radio = SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.RadioButton)
        val inGroup = hasParent(SemanticsMatcher.keyIsDefined(SemanticsProperties.SelectableGroup))
        onNodeWithText("Food").assert(radio).assert(inGroup).assertIsSelected().assertIsEnabled()
        onNodeWithText("Rent").assert(radio).assertIsNotSelected()
        onNodeWithText("Travel").assert(radio).assertIsNotEnabled()
    }

    @Test
    fun aTapSelectsWithASelectionHapticAndAReTapOnlyCallsOnReselect() = runComposeUiTest {
        val haptics = RecordingM3EHaptics()
        val events = mutableListOf<String>()
        var selected by mutableStateOf(false)
        showKit(haptics) {
            M3ESelectablePillChip(
                selected = selected,
                onSelect = {
                    events += "select"
                    selected = true
                },
                label = "Food",
                onReselect = { events += "reselect" },
            )
        }
        onNodeWithText("Food").performClick()
        assertEquals(listOf("select"), events)
        assertEquals(listOf(M3EHapticStyle.Selection), haptics.played)

        onNodeWithText("Food").assertIsSelected().performClick()
        assertEquals(listOf("select", "reselect"), events)
        assertEquals(listOf(M3EHapticStyle.Selection), haptics.played, "a re-tap plays nothing")
    }

    @Test
    fun withoutItsHapticsOrDisabled() = runComposeUiTest {
        val haptics = RecordingM3EHaptics()
        var picks = 0
        showKit(haptics) {
            Row {
                M3ESelectablePillChip(false, { picks++ }, "Quiet", enableHaptics = false)
                M3ESelectablePillChip(false, { picks += 10 }, "Off", enabled = false)
            }
        }
        onNodeWithText("Quiet").performClick()
        onNodeWithText("Off").performClick()
        assertEquals(1, picks, "the disabled pill takes no taps")
        assertEquals(emptyList(), haptics.played)
    }

    @Test
    fun theDrawnPillKeepsTheMinimumTouchHeight() = runComposeUiTest {
        // Drawn about 32dp high; laid out in 48dp, as Compose's chips.
        showKit {
            Box(Modifier.testTag("slot")) { M3ESelectablePillChip(false, {}, "A") }
        }
        onNodeWithTag("slot").assertHeightIsEqualTo(48.dp).assertWidthIsEqualTo(48.dp)
    }

    /** 11dp of padding, the 18dp icon and a 7dp gap before the label: 36dp. */
    private fun ComposeUiTest.labelInsetFromTheStart(direction: LayoutDirection): Float {
        showKit(direction = direction) {
            M3ESelectablePillChip(
                selected = false,
                onSelect = {},
                label = "Restaurants",
                modifier = Modifier.testTag("pill"),
                icon = Icons.Rounded.Restaurant,
            )
        }
        val pill = onNodeWithTag("pill").fetchSemanticsNode().boundsInRoot
        val label = onNodeWithText("Restaurants", useUnmergedTree = true).fetchSemanticsNode().boundsInRoot
        return if (direction == LayoutDirection.Ltr) label.left - pill.left else pill.right - label.right
    }

    @Test
    fun anIconComesBeforeTheLabel() = runComposeUiTest {
        val inset = labelInsetFromTheStart(LayoutDirection.Ltr)
        assertTrue(abs(inset - with(density) { 36.dp.toPx() }) <= 1f, "label $inset px from the left")
    }

    @Test
    fun anIconComesBeforeTheLabelOnTheRightInRightToLeft() = runComposeUiTest {
        val inset = labelInsetFromTheStart(LayoutDirection.Rtl)
        assertTrue(abs(inset - with(density) { 36.dp.toPx() }) <= 1f, "label $inset px from the right")
    }

    /** The pill's fill two frames after it is selected. */
    private fun ComposeUiTest.fillJustAfterSelecting(reducedMotion: Boolean): Pair<Color, Color> {
        var selected by mutableStateOf(false)
        val cs by showKit(reducedMotion = reducedMotion) {
            M3ESelectablePillChip(selected, {}, "Animated pill", Modifier.testTag("pill"))
        }
        waitForIdle()
        mainClock.autoAdvance = false
        selected = true
        repeat(2) {
            waitForIdle()
            mainClock.advanceTimeByFrame()
        }
        return fillOf("pill") to cs.secondaryContainer
    }

    @Test
    fun underReducedMotionTheColoursChangeAtOnce() = runComposeUiTest {
        val (fill, selected) = fillJustAfterSelecting(reducedMotion = true)
        assertTrue(fill.isNear(selected), "at once: $fill, expected $selected")
    }
}
