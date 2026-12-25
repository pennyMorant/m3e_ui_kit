package com.m3e.uikit.ui

import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.BarChart
import androidx.compose.material.icons.rounded.Home
import androidx.compose.material.icons.rounded.Settings
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.hapticfeedback.HapticFeedback
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertIsNotSelected
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.longClick
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.m3e.uikit.platform.M3EHapticStyle
import com.m3e.uikit.shell.M3ENavBar
import com.m3e.uikit.shell.M3ENavDestination
import com.m3e.uikit.shell.M3EShellNavBar
import com.m3e.uikit.shell.M3EShellNavBarStyle
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

/**
 * The Flutter kit's `M3EShellNavBarStyle`, ported: [M3EShellNavBar]'s
 * `style` and [M3ENavBar]'s `floatingStyle`. Its defaults are the bar as it
 * was (`ShellNavBarMathTest` and `M3EShellNavBarUiTest` run with them).
 */
@OptIn(ExperimentalTestApi::class)
class M3EShellNavBarStyleUiTest : UiTest() {

    private val destinations = listOf(
        M3ENavDestination("Home", Icons.Rounded.Home),
        M3ENavDestination("Stats", Icons.Rounded.BarChart, tooltip = "Statistics"),
        M3ENavDestination("Settings", Icons.Rounded.Settings),
    )

    private class RecordingHapticFeedback : HapticFeedback {
        val played = mutableListOf<HapticFeedbackType>()
        override fun performHapticFeedback(hapticFeedbackType: HapticFeedbackType) {
            played += hapticFeedbackType
        }
    }

    private class Recorded {
        val selections = mutableListOf<Int>()
        val previews = mutableListOf<Int?>()
        val haptics = RecordingM3EHaptics()
        val longPressHaptics = RecordingHapticFeedback()
    }

    /** The bar on destination 0 with [style]; it records what it reports and plays. */
    private fun ComposeUiTest.showBar(style: M3EShellNavBarStyle = M3EShellNavBarStyle()): Recorded {
        val recorded = Recorded()
        var current by mutableIntStateOf(0)
        showKit(recorded.haptics) {
            CompositionLocalProvider(LocalHapticFeedback provides recorded.longPressHaptics) {
                M3EShellNavBar(
                    currentIndex = current,
                    destinations = destinations,
                    onDestinationSelected = {
                        recorded.selections += it
                        current = it
                    },
                    modifier = Modifier.testTag("bar"),
                    onPreviewIndexChanged = { recorded.previews += it },
                    style = style,
                )
            }
        }
        waitForIdle()
        return recorded
    }

    private fun ComposeUiTest.slot(label: String): Rect =
        onNodeWithContentDescription(label).fetchSemanticsNode().boundsInRoot

    private fun ComposeUiTest.px(dp: Float): Float = with(density) { dp.dp.toPx() }

    @Test
    fun theDefaultsAreTheBarAsItWas() = runComposeUiTest {
        val style = M3EShellNavBarStyle()
        assertEquals(Color.Unspecified, style.containerColor)
        assertEquals(Color.Unspecified, style.indicatorColor)
        assertEquals(Color.Unspecified, style.selectedContentColor)
        assertEquals(Color.Unspecified, style.unselectedContentColor)
        assertEquals(Color.Unspecified, style.shadowColor)
        assertNull(style.labelStyle)
        assertEquals(6.dp, style.elevation)
        assertEquals(64.dp, style.minHeight)
        assertEquals(PaddingValues(8.dp), style.contentPadding)
        assertEquals(4.dp, style.itemSpacing)
        assertEquals(22.dp, style.iconSize)
        assertEquals(120.dp, style.maxLabelWidth)
        assertEquals(1.02f, style.dragScale)
        assertEquals(220, style.snapDurationMillis)
        assertTrue(style.enableDrag && style.enableHaptics && style.showSelectedLabel)

        showBar()
        val bar = onNodeWithTag("bar").fetchSemanticsNode().boundsInRoot
        assertEquals(px(64f), bar.height, 0.5f)
        assertEquals(bar.left + px(8f), slot("Home").left, 0.5f)
        assertEquals(slot("Home").right + px(4f), slot("Stats").left, 0.5f)
        assertEquals(px(48f), slot("Stats").width, 0.5f)
        assertTrue(slot("Home").width > px(48f), "the current destination shows its label")
    }

    @Test
    fun theStyleSetsTheBarsSizes() = runComposeUiTest {
        showBar(
            M3EShellNavBarStyle(
                minHeight = 80.dp,
                contentPadding = PaddingValues(horizontal = 12.dp, vertical = 8.dp),
                itemSpacing = 10.dp,
                iconSize = 40.dp,
            ),
        )
        val bar = onNodeWithTag("bar").fetchSemanticsNode().boundsInRoot
        assertEquals(px(80f), bar.height, 0.5f)
        assertEquals(bar.left + px(12f), slot("Home").left, 0.5f)
        assertEquals(slot("Home").right + px(10f), slot("Stats").left, 0.5f)
        // A 40dp icon with 12dp either side.
        assertEquals(px(64f), slot("Stats").width, 0.5f)
    }

    @Test
    fun theStyleSetsTheBarsColours() = runComposeUiTest {
        val container = Color(0xFFFFE0B2)
        val indicator = Color(0xFF1565C0)
        val selected = Color(0xFFFFFFFF)
        val unselected = Color(0xFFD81B60)
        showBar(
            M3EShellNavBarStyle(
                containerColor = container,
                indicatorColor = indicator,
                selectedContentColor = selected,
                unselectedContentColor = unselected,
            ),
        )
        val bar = onNodeWithTag("bar").fetchSemanticsNode().boundsInRoot
        val home = slot("Home")
        val stats = slot("Stats")
        val pixels = onRoot().captureToImage().toPixelMap()
        val fill = pixels[bar.left + px(4f), bar.center.y]
        assertTrue(fill.isNear(container), "bar $fill")
        val pill = pixels[home.left + px(4f), home.center.y]
        assertTrue(pill.isNear(indicator), "pill $pill")
        fun count(r: Rect, color: Color) =
            pixels.count(r.left.toInt(), r.top.toInt(), r.right.toInt(), r.bottom.toInt()) { it.isNear(color) }
        assertTrue(count(home, selected) > 10, "the current destination in its colour")
        assertTrue(count(stats, unselected) > 10, "the others in theirs")
        assertEquals(0, count(stats, selected))
    }

    @Test
    fun withoutTheSelectedLabelEachDestinationIsAnIconThatKeepsItsName() = runComposeUiTest {
        showBar(M3EShellNavBarStyle(showSelectedLabel = false))
        val tab = SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Tab)
        assertEquals(px(48f), slot("Home").width, 0.5f)
        onNodeWithContentDescription("Home").assert(tab).assertIsSelected()
        onNodeWithContentDescription("Stats").assert(tab).assertIsNotSelected()
    }

    @Test
    fun theLabelTakesTheStylesTextAndWidth() = runComposeUiTest {
        // 16dp + 22dp icon + 8dp + label + 16dp.
        showBar(M3EShellNavBarStyle(labelStyle = TextStyle(fontSize = 40.sp), maxLabelWidth = 30.dp))
        assertEquals(px(16f + 22f + 8f + 30f + 16f), slot("Home").width, 0.5f)
    }

    @Test
    fun withoutItsHapticsTheBarIsSilent() = runComposeUiTest {
        val recorded = showBar(M3EShellNavBarStyle(enableHaptics = false))
        onNodeWithContentDescription("Stats").performClick()
        assertEquals(listOf(1), recorded.selections)
        onNodeWithContentDescription("Settings").performTouchInput { longClick() }
        onNodeWithText("Settings").assertExists()
        assertEquals(emptyList(), recorded.haptics.played)
        assertTrue(HapticFeedbackType.LongPress !in recorded.longPressHaptics.played)
    }

    @Test
    fun withItsHapticsATapPlaysASelection() = runComposeUiTest {
        val recorded = showBar()
        onNodeWithContentDescription("Stats").performClick()
        assertEquals(listOf(M3EHapticStyle.Selection), recorded.haptics.played)
    }

    /** Drags from Home to Settings; returns what the bar reported. */
    private fun ComposeUiTest.dragHomeToSettings(style: M3EShellNavBarStyle): Recorded {
        val recorded = showBar(style)
        val bar = onNodeWithTag("bar").fetchSemanticsNode().boundsInRoot
        val from = slot("Home").center - bar.topLeft
        val to = slot("Settings").center - bar.topLeft
        onNodeWithTag("bar").performTouchInput {
            down(from)
            val steps = 12
            for (i in 1..steps) moveTo(from + (to - from) * (i / steps.toFloat()), delayMillis = 32)
            up()
        }
        waitForIdle()
        return recorded
    }

    @Test
    fun theIndicatorCanBeDraggedToADestination() = runComposeUiTest {
        val recorded = dragHomeToSettings(M3EShellNavBarStyle())
        assertEquals(listOf(2), recorded.selections)
        assertTrue(2 in recorded.previews, "previewed ${recorded.previews}")
    }

    @Test
    fun withoutDragOnlyTapsSelect() = runComposeUiTest {
        val recorded = dragHomeToSettings(M3EShellNavBarStyle(enableDrag = false))
        assertEquals(emptyList(), recorded.selections)
        assertEquals(emptyList(), recorded.previews)
        onNodeWithContentDescription("Settings").performClick()
        assertEquals(listOf(2), recorded.selections)
    }

    @Test
    fun theNavBarPassesItsFloatingStyleOn() = runComposeUiTest {
        showKit {
            M3ENavBar(
                currentIndex = 0,
                destinations = destinations,
                onDestinationSelected = {},
                floatingStyle = M3EShellNavBarStyle(showSelectedLabel = false),
            )
        }
        assertEquals(px(48f), slot("Home").width, 0.5f)
    }

    private operator fun Offset.times(f: Float) = Offset(x * f, y * f)
}
