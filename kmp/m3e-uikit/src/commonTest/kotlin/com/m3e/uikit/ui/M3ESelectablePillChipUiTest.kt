package com.m3e.uikit.ui

import androidx.compose.foundation.background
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
import androidx.compose.ui.graphics.compositeOver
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
import com.m3e.uikit.components.M3ESelectablePillStyle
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
    fun selectedIsSecondaryContainerAndUnselectedTheInsetSurface() = runComposeUiTest {
        val cs by showKit(reducedMotion = true) {
            Row {
                M3ESelectablePillChip(true, {}, "Selected pill", Modifier.testTag("on"))
                M3ESelectablePillChip(false, {}, "Other pill", Modifier.testTag("off"))
            }
        }
        // The extended insetSurfaceColor is surfaceContainerHigh.
        assertTrue(fillOf("on").isNear(cs.secondaryContainer), "selected: ${fillOf("on")}")
        assertTrue(fillOf("off").isNear(cs.surfaceContainerHigh), "unselected: ${fillOf("off")}")
    }

    @Test
    fun theOutlineStyleIsTransparentWithAnOutlineUntilSelected() = runComposeUiTest {
        val cs by showKit(reducedMotion = true) {
            Row(Modifier.background(Color.White)) {
                M3ESelectablePillChip(
                    selected = true,
                    onSelect = {},
                    label = "Selected pill",
                    modifier = Modifier.testTag("on"),
                    style = M3ESelectablePillStyle.FilledSelectedOutlineRest,
                )
                M3ESelectablePillChip(
                    selected = false,
                    onSelect = {},
                    label = "Other pill",
                    modifier = Modifier.testTag("off"),
                    style = M3ESelectablePillStyle.FilledSelectedOutlineRest,
                )
            }
        }
        // The page behind it shows through.
        assertTrue(fillOf("off").isNear(Color.White), "unselected fill: ${fillOf("off")}")
        assertTrue(fillOf("on").isNear(cs.secondaryContainer), "selected fill: ${fillOf("on")}")

        fun outlinePixels(tag: String): Int {
            val pixels = onNodeWithTag(tag).captureToImage().toPixelMap()
            return pixels.count(0, 0, pixels.width, pixels.height) { it.isNear(cs.outlineVariant, 0.06f) }
        }
        assertTrue(outlinePixels("off") > 20, "an outline while unselected: ${outlinePixels("off")}")
        assertEquals(0, outlinePixels("on"), "no outline once selected")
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
    fun aDisabledPillKeepsItsFillWithItsContentInTheDisabledColour() = runComposeUiTest {
        // As SegmentedButtonDefaults.colors(): the selected pill stays
        // selected-looking; its label turns onSurface at 38%.
        val cs by showKit(reducedMotion = true) {
            Row(Modifier.background(Color.White)) {
                M3ESelectablePillChip(true, {}, "Selected", Modifier.testTag("on"), enabled = false)
                M3ESelectablePillChip(false, {}, "Other", Modifier.testTag("off"), enabled = false)
            }
        }
        assertTrue(fillOf("on").isNear(cs.secondaryContainer), "selected fill: ${fillOf("on")}")
        assertTrue(
            fillOf("off").isNear(cs.surfaceContainerHigh),
            "unselected fill: ${fillOf("off")}",
        )
        for (label in listOf("Selected", "Other")) {
            assertEquals(
                cs.onSurface.copy(alpha = 0.38f),
                onNodeWithText(label, useUnmergedTree = true).textLayout().layoutInput.style.color,
                label,
            )
        }
    }

    @Test
    fun aDisabledOutlinedPillHasADisabledChipsOutline() = runComposeUiTest {
        val cs by showKit(reducedMotion = true) {
            Row(Modifier.background(Color.White)) {
                M3ESelectablePillChip(
                    false, {}, "Off", Modifier.testTag("pill"),
                    enabled = false,
                    style = M3ESelectablePillStyle.FilledSelectedOutlineRest,
                )
            }
        }
        val pixels: PixelMap = onNodeWithTag("pill").captureToImage().toPixelMap()
        // The outline's top edge, mid-pill: 1dp inside the 48dp slot's drawn pill.
        val column = pixels.width / 2
        var edge = Color.White
        for (y in 0 until pixels.height / 2) {
            val c = pixels[column, y]
            if (!c.isNear(Color.White, 0.005f)) { edge = c; break }
        }
        val expected = cs.onSurface.copy(alpha = 0.12f).compositeOver(Color.White)
        assertTrue(edge.isNear(expected), "outline $edge, expected $expected")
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

    @Test
    fun otherwiseTheColoursChangeOver160ms() = runComposeUiTest {
        val (fill, selected) = fillJustAfterSelecting(reducedMotion = false)
        assertTrue(!fill.isNear(selected, 0.01f), "still changing: $fill")
    }
}
