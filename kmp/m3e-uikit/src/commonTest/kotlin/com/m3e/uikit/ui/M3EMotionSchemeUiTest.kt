package com.m3e.uikit.ui

import androidx.compose.animation.core.FiniteAnimationSpec
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.MotionScheme
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toPixelMap
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.semantics.getOrNull
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.captureToImage
import androidx.compose.ui.test.hasClickAction
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.runComposeUiTest
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.m3e.uikit.components.M3EAddFab
import com.m3e.uikit.components.M3EExpandablePillTile
import com.m3e.uikit.components.M3EPillSegmentItem
import com.m3e.uikit.components.M3EPillSegmentedControl
import com.m3e.uikit.components.M3ESelectablePillChip
import com.m3e.uikit.components.M3EStepSliderCard
import com.m3e.uikit.primitives.M3ECurrencyText
import com.m3e.uikit.primitives.M3EPressableCard
import com.m3e.uikit.primitives.M3EStaggeredEntrance
import com.m3e.uikit.theme.M3ETheme
import kotlin.math.abs
import kotlin.math.roundToInt
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertSame
import kotlin.test.assertTrue

/**
 * The kit's own components move with the springs of the theme's
 * [MotionScheme], as Material's components do, so an app's choice of scheme
 * reaches them too.
 *
 * Each test gives the theme [Measured], whose six specs are linear tweens of
 * different lengths, and reads a component halfway through one of them:
 * only the spec the component should use puts it halfway then.
 */
@OptIn(ExperimentalTestApi::class)
class M3EMotionSchemeUiTest : UiTest() {

    private object Measured : MotionScheme {
        // Each a third or more longer than the one before, so halfway
        // through one, the next is under 38% of the way and the one
        // before over 55%.
        const val FAST_EFFECTS = 300
        const val FAST_SPATIAL = 450
        const val DEFAULT_EFFECTS = 600
        const val DEFAULT_SPATIAL = 900
        const val SLOW_EFFECTS = 1300
        const val SLOW_SPATIAL = 1800

        private fun <T> linear(ms: Int): FiniteAnimationSpec<T> = tween(ms, easing = LinearEasing)
        override fun <T> fastSpatialSpec(): FiniteAnimationSpec<T> = linear(FAST_SPATIAL)
        override fun <T> defaultSpatialSpec(): FiniteAnimationSpec<T> = linear(DEFAULT_SPATIAL)
        override fun <T> slowSpatialSpec(): FiniteAnimationSpec<T> = linear(SLOW_SPATIAL)
        override fun <T> fastEffectsSpec(): FiniteAnimationSpec<T> = linear(FAST_EFFECTS)
        override fun <T> defaultEffectsSpec(): FiniteAnimationSpec<T> = linear(DEFAULT_EFFECTS)
        override fun <T> slowEffectsSpec(): FiniteAnimationSpec<T> = linear(SLOW_EFFECTS)
    }

    /**
     * How far [read] has gone from where it was to where it settles, half of
     * [durationMs] after [change]: 0 where it was, 1 where it settles.
     */
    private fun ComposeUiTest.progressHalfway(
        durationMs: Int,
        change: () -> Unit,
        read: () -> Float,
    ): Float {
        waitForIdle()
        val start = read()
        mainClock.autoAdvance = false
        change()
        waitForIdle()
        mainClock.advanceTimeBy(durationMs / 2L)
        val halfway = read()
        mainClock.autoAdvance = true
        waitForIdle()
        val end = read()
        assertTrue(abs(end - start) > 1e-3f, "it moves: $start to $end")
        return (halfway - start) / (end - start)
    }

    /** Asserts that [progress] is about half, a frame or two late at most. */
    private fun assertHalfway(progress: Float, what: String) {
        assertTrue(progress in 0.38f..0.55f, "$what is ${(progress * 100).roundToInt()}% of the way at half time")
    }

    /** The channel of [color] that differs most between [from] and [to]. */
    private fun channel(color: Color, from: Color, to: Color): Float {
        val pairs = listOf(from.red to to.red, from.green to to.green, from.blue to to.blue)
        val i = pairs.indices.maxBy { abs(pairs[it].first - pairs[it].second) }
        return listOf(color.red, color.green, color.blue)[i]
    }

    /** The fill of [tag]'s node 6dp in from its start, on its middle line. */
    private fun ComposeUiTest.fillOf(tag: String): Color {
        val pixels = onNodeWithTag(tag).captureToImage().toPixelMap()
        return pixels[with(density) { 6.dp.toPx() }, pixels.height / 2f]
    }

    /** Halfway through the default effects spring, measured on one channel. */
    private fun ComposeUiTest.colourProgress(tag: String, change: () -> Unit): Float {
        waitForIdle()
        val from = fillOf(tag)
        mainClock.autoAdvance = false
        change()
        waitForIdle()
        mainClock.advanceTimeBy(Measured.DEFAULT_EFFECTS / 2L)
        val halfway = fillOf(tag)
        mainClock.autoAdvance = true
        waitForIdle()
        val to = fillOf(tag)
        val start = channel(from, from, to)
        return (channel(halfway, from, to) - start) / (channel(to, from, to) - start)
    }

    @Test
    fun theThemePassesItsSchemeToMaterial() = runComposeUiTest {
        var seen: MotionScheme? = null
        setContent { M3ETheme(useDynamicColor = false, motionScheme = Measured) { seen = MaterialTheme.motionScheme } }
        waitForIdle()
        assertSame(Measured, seen)
    }

    @Test
    fun aPillChangesColourWithTheDefaultEffectsSpring() = runComposeUiTest {
        var selected by mutableStateOf(false)
        showKit(motionScheme = Measured) { M3ESelectablePillChip(selected, {}, "Pill", Modifier.testTag("pill")) }
        assertHalfway(colourProgress("pill") { selected = true }, "the pill's colour")
    }

    @Test
    fun aSegmentChangesColourWithTheDefaultEffectsSpring() = runComposeUiTest {
        var value by mutableStateOf(0)
        val items = listOf(M3EPillSegmentItem(0, "Day"), M3EPillSegmentItem(1, "Week"))
        showKit(motionScheme = Measured) {
            M3EPillSegmentedControl(value, items, { value = it }, Modifier.testTag("control"))
        }
        // The second segment's fill, sampled 6dp in from its start.
        val week = onNodeWithText("Week").fetchSemanticsNode().boundsInRoot
        val control = onNodeWithTag("control").fetchSemanticsNode().boundsInRoot
        fun weekFill(): Float {
            val pixels = onNodeWithTag("control").captureToImage().toPixelMap()
            val x = week.left - control.left + with(density) { 6.dp.toPx() }
            return pixels[x, pixels.height / 2f].let { it.red + it.green + it.blue }
        }
        assertHalfway(progressHalfway(Measured.DEFAULT_EFFECTS, { value = 1 }, ::weekFill), "the segment's colour")
    }

    @Test
    fun aTileOpensWithTheDefaultSpatialSpring() = runComposeUiTest {
        showKit(motionScheme = Measured) {
            M3EExpandablePillTile(
                icon = Icons.Default.Settings,
                title = "Language",
                subtitle = "For the whole app",
                items = listOf("English", "French"),
                selected = "English",
                labelOf = { it },
                selectedBadgeLabel = "EN",
                onSelect = {},
                modifier = Modifier.testTag("tile"),
            )
        }
        val progress = progressHalfway(
            Measured.DEFAULT_SPATIAL,
            { onNodeWithText("Language").performClick() },
        ) { onNodeWithTag("tile").fetchSemanticsNode().boundsInRoot.height }
        assertHalfway(progress, "the tile's height")
    }

    @Test
    fun theSliderReadoutCountsWithTheDefaultEffectsSpring() = runComposeUiTest {
        var value by mutableStateOf(0f)
        showKit(motionScheme = Measured) {
            M3EStepSliderCard(
                title = "Budget",
                value = value,
                onValueChange = { value = it },
                valueRange = 0f..100f,
                steps = 0,
                valueFormatter = { it.roundToInt().toString() },
            )
        }
        val number = SemanticsMatcher("a number") {
            it.config.getOrNull(SemanticsProperties.Text)?.firstOrNull()?.text?.toIntOrNull() != null
        }
        fun readout(): Float =
            onNode(number, useUnmergedTree = true).fetchSemanticsNode()
                .config[SemanticsProperties.Text].first().text.toFloat()
        assertHalfway(progressHalfway(Measured.DEFAULT_EFFECTS, { value = 100f }, ::readout), "the readout")
    }

    @Test
    fun theAddButtonPopsWithTheFastSpatialSpring() = runComposeUiTest {
        var expanded by mutableStateOf(false)
        showKit(motionScheme = Measured) { M3EAddFab(onClick = {}, expanded = expanded) }
        val button = SemanticsMatcher.expectValue(SemanticsProperties.Role, Role.Button)
        fun width() = onNode(button).fetchSemanticsNode().boundsInRoot.width
        waitForIdle()
        val full = width()
        mainClock.autoAdvance = false
        expanded = true
        waitForIdle()
        mainClock.advanceTimeBy(Measured.FAST_SPATIAL / 2L)
        // It snaps to 93% and grows back to 100%.
        val progress = (width() / full - 0.93f) / 0.07f
        mainClock.autoAdvance = true
        assertHalfway(progress, "the pop")
    }

    @Test
    fun aPressedCardShrinksWithTheFastSpatialSpring() = runComposeUiTest {
        showKit(motionScheme = Measured) {
            M3EPressableCard(onClick = {}) { Box(Modifier.size(200.dp, 100.dp)) }
        }
        fun width() = onNode(hasClickAction()).fetchSemanticsNode().boundsInRoot.width
        waitForIdle()
        val full = width()
        mainClock.autoAdvance = false
        onNode(hasClickAction()).performTouchInput { down(center) }
        mainClock.advanceTimeBy(Measured.FAST_SPATIAL / 2L)
        // M3ETokens.MOTION_PRESS_SCALE is 97.5%.
        val progress = (1f - width() / full) / 0.025f
        onNode(hasClickAction()).performTouchInput { up() }
        mainClock.autoAdvance = true
        assertHalfway(progress, "the press")
    }

    @Test
    fun anEntranceGlidesWithTheDefaultSpatialSpring() = runComposeUiTest {
        var shown by mutableStateOf(false)
        showKit(motionScheme = Measured) {
            Column {
                Box(Modifier.size(10.dp).testTag("anchor"))
                if (shown) {
                    M3EStaggeredEntrance(index = 0) { Box(Modifier.size(40.dp).testTag("item")) }
                }
            }
        }
        waitForIdle()
        mainClock.autoAdvance = false
        shown = true
        waitForIdle()
        mainClock.advanceTimeBy(Measured.DEFAULT_SPATIAL / 2L)
        val glide = with(density) { 12.dp.toPx() }
        val anchor = onNodeWithTag("anchor").fetchSemanticsNode().boundsInRoot.bottom
        val left = onNodeWithTag("item").fetchSemanticsNode().boundsInRoot.top - anchor
        mainClock.autoAdvance = true
        assertHalfway(1f - left / glide, "the glide")
    }

    @Test
    fun aNewAmountRisesWithTheDefaultSpatialSpring() = runComposeUiTest {
        var amount by mutableStateOf("$1.00")
        showKit(motionScheme = Measured) {
            Box(Modifier.testTag("box")) {
                M3ECurrencyText(amount, TextStyle(fontSize = 40.sp), Color.Black, dimCents = false)
            }
        }
        waitForIdle()
        val box = onNodeWithTag("box").fetchSemanticsNode().boundsInRoot
        mainClock.autoAdvance = false
        amount = "$2.00"
        waitForIdle()
        mainClock.advanceTimeBy(Measured.DEFAULT_SPATIAL / 2L)
        val top = onNodeWithText("$2.00").fetchSemanticsNode().boundsInRoot.top - box.top
        mainClock.autoAdvance = true
        waitForIdle()
        val rise = box.height * 0.12f
        assertEquals(0f, onNodeWithText("$2.00").fetchSemanticsNode().boundsInRoot.top - box.top, 0.5f)
        assertHalfway(1f - top / rise, "the rise")
    }
}
