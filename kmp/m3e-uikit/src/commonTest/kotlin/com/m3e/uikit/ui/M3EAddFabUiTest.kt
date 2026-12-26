package com.m3e.uikit.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.hapticfeedback.HapticFeedback
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertCountEquals
import androidx.compose.ui.test.assertHasClickAction
import androidx.compose.ui.test.assertIsEnabled
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.longClick
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.dp
import com.m3e.uikit.components.M3EAddFab
import com.m3e.uikit.platform.M3EHapticStyle
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/** The Flutter kit's `M3EAddFab`, ported (parity round, part 3). */
@OptIn(ExperimentalTestApi::class)
class M3EAddFabUiTest : UiTest() {

    private val button = SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Button)

    private class RecordingHapticFeedback : HapticFeedback {
        val played = mutableListOf<HapticFeedbackType>()
        override fun performHapticFeedback(hapticFeedbackType: HapticFeedbackType) {
            played += hapticFeedbackType
        }
    }

    /** The FAB's bounds on screen, as drawn (its pop and press scale it). */
    private fun ComposeUiTest.fabBounds(): Rect = onNode(button).fetchSemanticsNode().boundsInRoot

    @Test
    fun itIsAButtonNamedByItsTooltip() = runComposeUiTest {
        var enabled by mutableStateOf(true)
        showKit { M3EAddFab(onClick = {}, enabled = enabled, tooltip = "Add entry") }
        onNodeWithContentDescription("Add entry").assert(button).assertHasClickAction().assertIsEnabled()
            .assert(SemanticsMatcher.keyIsDefined(SemanticsActions.OnLongClick))
        // One node: TooltipBox adds none of its own.
        onAllNodes(SemanticsMatcher.keyIsDefined(SemanticsActions.OnLongClick)).assertCountEquals(1)
        enabled = false
        waitForIdle()
        onNodeWithContentDescription("Add entry").assert(button).assertIsNotEnabled()
    }

    @Test
    fun withoutATooltipItIsAnUnnamedButton() = runComposeUiTest {
        showKit { M3EAddFab(onClick = {}) }
        onNode(button).assertHasClickAction()
            .assert(SemanticsMatcher.keyNotDefined(SemanticsProperties.ContentDescription))
    }

    @Test
    fun aClickPlaysALightHapticAndCallsOnClick() = runComposeUiTest {
        val haptics = RecordingM3EHaptics()
        val events = mutableListOf<String>()
        showKit(haptics) {
            M3EAddFab(
                onClick = { events += "click after ${haptics.played}" },
                tooltip = "Add",
            )
        }
        onNodeWithContentDescription("Add").performClick()
        assertEquals(listOf("click after [Light]"), events)
        assertEquals(listOf(M3EHapticStyle.Light), haptics.played)
    }

    @Test
    fun disabledItTakesNoClicksAndIsDrawnInTheDisabledColours() = runComposeUiTest {
        val haptics = RecordingM3EHaptics()
        var clicks = 0
        val cs by showKit(haptics) {
            Box(Modifier.background(Color.White).padding(8.dp)) {
                M3EAddFab(onClick = { clicks++ }, enabled = false)
            }
        }
        onNode(button).performClick()
        assertEquals(0, clicks)
        assertEquals(emptyList(), haptics.played)
        val fab = fabBounds()
        val pixels = onRoot().captureToImage().toPixelMap()
        val fill = pixels[fab.left + with(density) { 8.dp.toPx() }, fab.center.y]
        // Material Components' disabled M3 FAB: onSurface at 12%, its icon
        // onSurface at 38%, as a disabled button's.
        val container = cs.onSurface.copy(alpha = 0.12f).compositeOver(Color.White)
        assertTrue(fill.isNear(container), "fill $fill, expected $container")
        val plus = pixels[fab.center.x, fab.center.y]
        val icon = cs.onSurface.copy(alpha = 0.38f).compositeOver(container)
        assertTrue(plus.isNear(icon), "icon $plus, expected $icon")
    }

    @Test
    fun itIs64dpAndPrimaryContainerClosedThenPrimaryOpen() = runComposeUiTest {
        var expanded by mutableStateOf(false)
        val cs by showKit(reducedMotion = true) { M3EAddFab(onClick = {}, expanded = expanded) }
        val fab = fabBounds()
        assertEquals(with(density) { 64.dp.toPx() }, fab.width, 0.5f)
        assertEquals(with(density) { 64.dp.toPx() }, fab.height, 0.5f)

        fun fill() = onRoot().captureToImage().toPixelMap()[fab.left + with(density) { 8.dp.toPx() }, fab.center.y]
        assertTrue(fill().isNear(cs.primaryContainer), "closed: ${fill()}")
        expanded = true
        waitForIdle()
        assertTrue(fill().isNear(cs.primary), "open: ${fill()}")
    }

    @Test
    fun openTheIconTurnsAPlusIntoACross() = runComposeUiTest {
        // The plus's upright arm crosses the icon's middle column above its
        // centre; turned 45 degrees, nothing does.
        var expanded by mutableStateOf(false)
        val cs by showKit(reducedMotion = true) { M3EAddFab(onClick = {}, expanded = expanded) }
        fun armPixels(color: Color): Int {
            val fab = fabBounds()
            val pixels = onRoot().captureToImage().toPixelMap()
            val x = fab.center.x.toInt()
            val top = (fab.center.y - with(density) { 6.dp.toPx() }).toInt()
            val bottom = (fab.center.y - with(density) { 3.dp.toPx() }).toInt()
            return pixels.count(x, top, x + 1, bottom) { it.isNear(color, 0.08f) }
        }
        assertTrue(armPixels(cs.onPrimaryContainer) > 0, "closed: an upright arm")
        expanded = true
        waitForIdle()
        assertEquals(0, armPixels(cs.onPrimary), "open: no upright arm")
    }

    /** The FAB's width a few frames after it opens, as a share of 64dp. */
    private fun ComposeUiTest.scaleJustAfterOpening(reducedMotion: Boolean): Float {
        var expanded by mutableStateOf(false)
        showKit(reducedMotion = reducedMotion) { M3EAddFab(onClick = {}, expanded = expanded) }
        waitForIdle()
        mainClock.autoAdvance = false
        expanded = true
        repeat(4) {
            waitForIdle()
            mainClock.advanceTimeByFrame()
        }
        val scale = fabBounds().width / with(density) { 64.dp.toPx() }
        mainClock.autoAdvance = true
        waitForIdle()
        assertEquals(1f, fabBounds().width / with(density) { 64.dp.toPx() }, 0.005f, "settles at full size")
        return scale
    }

    @Test
    fun openingPlaysThePop() = runComposeUiTest {
        val scale = scaleJustAfterOpening(reducedMotion = false)
        assertTrue(scale < 0.99f && scale >= 0.93f - 0.005f, "popping: $scale")
    }

    @Test
    fun underReducedMotionThereIsNoPop() = runComposeUiTest {
        assertEquals(1f, scaleJustAfterOpening(reducedMotion = true), 0.005f)
    }

    @Test
    fun pressedItShrinksTo93Percent() = runComposeUiTest {
        showKit { M3EAddFab(onClick = {}) }
        onNode(button).performTouchInput { down(center) }
        waitForIdle()
        assertEquals(0.93f, fabBounds().width / with(density) { 64.dp.toPx() }, 0.005f)
        onNode(button).performTouchInput { up() }
        waitForIdle()
        assertEquals(1f, fabBounds().width / with(density) { 64.dp.toPx() }, 0.005f)
    }

    @Test
    fun aLongPressShowsTheTooltipWithTheLongPressHaptic() = runComposeUiTest {
        val haptics = RecordingHapticFeedback()
        var clicks = 0
        showKit {
            CompositionLocalProvider(LocalHapticFeedback provides haptics) {
                Box(Modifier.padding(top = 80.dp)) { M3EAddFab(onClick = { clicks++ }, tooltip = "New entry") }
            }
        }
        onNodeWithText("New entry").assertDoesNotExist()
        onNodeWithContentDescription("New entry").performTouchInput { longClick() }
        onNodeWithText("New entry").assertExists()
        assertEquals(0, clicks)
        assertTrue(HapticFeedbackType.LongPress in haptics.played, "played ${haptics.played}")
    }
}
