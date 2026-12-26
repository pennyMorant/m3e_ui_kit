package com.m3e.uikit.ui

import androidx.compose.material3.SliderState
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.SemanticsNodeInteraction
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performSemanticsAction
import androidx.compose.ui.test.v2.runComposeUiTest
import com.m3e.uikit.components.M3EEmptyStateCard
import com.m3e.uikit.components.M3EErrorStateCard
import com.m3e.uikit.components.M3EStepSliderCard
import com.m3e.uikit.components.StepSliderMath
import com.m3e.uikit.platform.LocalM3EHapticsOverride
import com.m3e.uikit.platform.M3EHapticFeedback
import com.m3e.uikit.platform.M3EHapticStyle
import com.m3e.uikit.theme.M3EMetricTileStyle
import com.m3e.uikit.theme.M3EMetricTone
import com.m3e.uikit.theme.M3ETheme
import kotlin.math.roundToInt
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotEquals
import kotlin.test.assertTrue

/**
 * Behaviour the components' KDoc promises: the haptics they play (or not),
 * what their readouts show, and the colours of their tones.
 */
@OptIn(ExperimentalTestApi::class)
class M3EComponentsBehaviourUiTest : UiTest() {

    private class RecordingHaptics : M3EHapticFeedback {
        val played = mutableListOf<M3EHapticStyle>()
        override fun perform(style: M3EHapticStyle) {
            played += style
        }
    }

    private fun ComposeUiTest.show(haptics: RecordingHaptics, content: @Composable () -> Unit) {
        setContent {
            M3ETheme(useDynamicColor = false) {
                CompositionLocalProvider(LocalM3EHapticsOverride provides haptics, content = content)
            }
        }
    }

    @Test
    fun theEmptyStateCardsActionPlaysALightHaptic() = runComposeUiTest {
        val haptics = RecordingHaptics()
        var actions = 0
        show(haptics) {
            M3EEmptyStateCard(
                title = "Nothing yet",
                subtitle = "Add the first one",
                actionLabel = "Add",
                onAction = { actions++ },
            )
        }
        onNodeWithText("Add").performClick()
        assertEquals(1, actions)
        assertEquals(listOf(M3EHapticStyle.Light), haptics.played)
    }

    @Test
    fun theErrorStateCardsRetryPlaysALightHaptic() = runComposeUiTest {
        val haptics = RecordingHaptics()
        var retries = 0
        show(haptics) {
            M3EErrorStateCard(title = "Couldn't load", message = "Failed", onRetry = { retries++ })
        }
        onNodeWithText("Retry").performClick()
        assertEquals(1, retries)
        assertEquals(listOf(M3EHapticStyle.Light), haptics.played)
    }

    private fun ComposeUiTest.slider(): SemanticsNodeInteraction =
        onNode(SemanticsMatcher.keyIsDefined(SemanticsActions.SetProgress))

    // Whether the slider took the value does not matter: the tests check it.
    private fun SemanticsNodeInteraction.moveTo(value: Float) =
        performSemanticsAction(SemanticsActions.SetProgress) { val _ = it(value) }

    @Test
    fun aContinuousStepSliderPlaysNoHaptics() = runComposeUiTest {
        // As Material's Slider: a continuous one has no stops to tick at,
        // not even the middle of its range.
        val haptics = RecordingHaptics()
        var value by mutableFloatStateOf(50f)
        show(haptics) {
            M3EStepSliderCard(
                title = "Volume",
                value = value,
                onValueChange = { value = it },
                valueRange = 0f..100f,
                steps = 0,
                valueFormatter = { it.toString() },
            )
        }
        for (next in listOf(10f, 49f, 51f, 90f)) slider().moveTo(next)
        waitForIdle()
        assertEquals(90f, value)
        assertEquals(emptyList(), haptics.played)
    }

    @Test
    fun aSteppedSliderPlaysOneHapticForEachStopReached() = runComposeUiTest {
        // Stops at 0, 25, 50, 75 and 100. The caller's 40 is on none: the
        // slider shows it at the nearest, 50.
        val haptics = RecordingHaptics()
        var value by mutableFloatStateOf(40f)
        show(haptics) {
            M3EStepSliderCard(
                title = "Days",
                value = value,
                onValueChange = { value = it },
                valueRange = 0f..100f,
                steps = 3,
                valueFormatter = { it.toString() },
            )
        }
        slider().moveTo(50f)
        waitForIdle()
        assertEquals(40f, value, "the thumb was already at 50")
        assertEquals(0, haptics.played.size)

        slider().moveTo(25f)
        waitForIdle()
        assertEquals(25f, value)
        assertEquals(1, haptics.played.size, "50 to 25")

        slider().moveTo(100f)
        waitForIdle()
        assertEquals(2, haptics.played.size, "25 to 100")

        // The caller resets the value; reaching 100 again is a stop reached.
        value = 0f
        waitForIdle()
        slider().moveTo(100f)
        waitForIdle()
        assertEquals(3, haptics.played.size, "0 to 100")
        assertTrue(haptics.played.all { it == M3EHapticStyle.Selection })
    }

    @Test
    fun aSteppedSlidersReadoutCountsThroughItsStops() = runComposeUiTest {
        mainClock.autoAdvance = false
        val shown = mutableListOf<Float>()
        var value by mutableFloatStateOf(0f)
        show(RecordingHaptics()) {
            M3EStepSliderCard(
                title = "Days",
                value = value,
                onValueChange = { value = it },
                valueRange = 0f..100f,
                steps = 3,
                valueFormatter = { shown += it; it.toString() },
            )
        }
        mainClock.advanceTimeByFrame()
        value = 100f
        waitForIdle()
        repeat(20) { mainClock.advanceTimeByFrame() }

        val stops = setOf(0f, 25f, 50f, 75f, 100f)
        assertTrue(shown.all { it in stops }, "only stops: $shown")
        assertTrue(shown.any { it == 50f || it == 75f }, "the stops between: $shown")
        assertEquals(100f, shown.last())
    }

    @Test
    fun aSteppedSlidersReadoutShowsTheStopItsThumbIsAt() = runComposeUiTest {
        val shown = mutableListOf<Float>()
        show(RecordingHaptics()) {
            M3EStepSliderCard(
                title = "Days",
                value = 40f,
                onValueChange = {},
                valueRange = 0f..100f,
                steps = 3,
                valueFormatter = { shown += it; it.toString() },
            )
        }
        waitForIdle()
        assertEquals(setOf(50f), shown.toSet())
    }

    @Test
    fun aSteppedSliderPlaysNoHapticForTheStopItShows() = runComposeUiTest {
        // Stops every 10. Material's slider names its fourth stop in two
        // ways: 30 in its state, 30.000002 through the accessibility action
        // (Slider.kt's setProgress lerps in Float). Both are the stop the
        // thumb is at: no haptic, and the caller's value stays.
        val haptics = RecordingHaptics()
        var value by mutableFloatStateOf(30f)
        val asked = mutableListOf<Float>()
        show(haptics) {
            M3EStepSliderCard(
                title = "Volume",
                value = value,
                onValueChange = { asked += it; value = it },
                valueRange = 0f..100f,
                steps = 9,
                valueFormatter = { it.toString() },
            )
        }
        slider().moveTo(30f)
        waitForIdle()
        assertEquals(emptyList(), asked)
        assertEquals(30f, value)
        assertEquals(emptyList(), haptics.played)

        // Each stop reached is one haptic; asking again for the one shown
        // (30 is the stop Material's action misnames) is none.
        for (next in listOf(40f, 40f, 30f, 30f)) slider().moveTo(next)
        waitForIdle()
        assertEquals(listOf(40f, 30f), asked)
        assertEquals(2, haptics.played.size)
    }

    @Test
    fun aSteppedSliderReportsOnlyItsStops() = runComposeUiTest {
        // Stops at -10, 0 and 10. Material's accessibility action hands a
        // value below 0 over as it is (its search for the nearest stop
        // starts from the value itself); the caller gets the stop, -10.
        var value by mutableFloatStateOf(0f)
        show(RecordingHaptics()) {
            M3EStepSliderCard(
                title = "Balance",
                value = value,
                onValueChange = { value = it },
                valueRange = -10f..10f,
                steps = 1,
                valueFormatter = { it.toString() },
            )
        }
        slider().moveTo(-6f)
        waitForIdle()
        assertEquals(-10f, value)
    }

    private fun ComposeUiTest.sliderValue(): Float =
        slider().fetchSemanticsNode().config[SemanticsProperties.ProgressBarRangeInfo].current

    @Test
    fun aSteppedSlidersReadoutShowsTheStopItsThumbIsAtHalfwayBetweenTwo() = runComposeUiTest {
        // 12.5 is as near 0 as 25: Material's slider puts its thumb at the
        // lower (SliderState keeps the first of equally near stops).
        val shown = mutableListOf<Float>()
        show(RecordingHaptics()) {
            M3EStepSliderCard(
                title = "Days",
                value = 12.5f,
                onValueChange = {},
                valueRange = 0f..100f,
                steps = 3,
                valueFormatter = { shown += it; it.toString() },
            )
        }
        waitForIdle()
        assertEquals(0f, sliderValue())
        assertEquals(setOf(0f), shown.toSet())
    }

    @Test
    fun aContinuousSlidersReadoutStaysInItsRange() = runComposeUiTest {
        // The thumb stops at the end; so does the readout.
        val shown = mutableListOf<Float>()
        var value by mutableFloatStateOf(1.5f)
        show(RecordingHaptics()) {
            M3EStepSliderCard(
                title = "Opacity",
                value = value,
                onValueChange = { value = it },
                valueRange = 0f..1f,
                steps = 0,
                valueFormatter = { shown += it; "${(it * 100).roundToInt()}%" },
            )
        }
        waitForIdle()
        assertEquals(1f, sliderValue())
        assertEquals(setOf(1f), shown.toSet())
        onNodeWithText("100%").assertExists()

        shown.clear()
        mainClock.autoAdvance = false
        value = -0.5f
        waitForIdle()
        repeat(20) { mainClock.advanceTimeByFrame() }
        assertEquals(0f, sliderValue())
        assertTrue(shown.all { it in 0f..1f }, "in range: $shown")
        assertEquals(0f, shown.last())
    }

    @Test
    fun snapMovesAValueToTheNearestStop() {
        assertEquals(25f, StepSliderMath.snap(30f, 0f..100f, steps = 3))
        assertEquals(50f, StepSliderMath.snap(40f, 0f..100f, steps = 3))
        assertEquals(15f, StepSliderMath.snap(14f, 10f..20f, steps = 1))
        assertEquals(30f, StepSliderMath.snap(30f, 0f..100f, steps = 0), "continuous")
        assertEquals(5f, StepSliderMath.snap(5f, 5f..5f, steps = 3), "an empty range")
    }

    @Test
    fun snapKeepsAValueInRange() {
        assertEquals(100f, StepSliderMath.snap(150f, 0f..100f, steps = 0), "continuous, above")
        assertEquals(0f, StepSliderMath.snap(-1f, 0f..100f, steps = 0), "continuous, below")
        assertEquals(100f, StepSliderMath.snap(150f, 0f..100f, steps = 3), "stepped, above")
        assertEquals(5f, StepSliderMath.snap(7f, 5f..5f, steps = 3), "an empty range")
    }

    @Test
    fun snapGoesToTheLowerStopHalfwayBetweenTwo() {
        // As SliderState: the first of equally near stops.
        assertEquals(0f, StepSliderMath.snap(12.5f, 0f..100f, steps = 3))
        assertEquals(10f, StepSliderMath.snap(11.25f, 10f..20f, steps = 3))
        assertEquals(25f, StepSliderMath.snap(12.6f, 0f..100f, steps = 3))
    }

    @Test
    fun snapGivesTheStopsMaterialsSliderHolds() {
        // The ends are the range's, whatever the step's rounding.
        for ((range, steps) in listOf(0.1f..0.7f to 2, 0f..0.7f to 2, 0.1f..0.9f to 6, 0f..100f to 9, 0.3f..1.7f to 4)) {
            assertEquals(range.endInclusive, StepSliderMath.snap(range.endInclusive, range, steps), "$range / $steps")
            assertEquals(range.start, StepSliderMath.snap(range.start, range, steps), "$range / $steps")
        }
        assertEquals(30f, StepSliderMath.snap(30.000002f, 0f..100f, steps = 9))
    }

    @Test
    fun snapAgreesWithMaterialsSliderStateEverywhere() {
        // The readout shows the stop the thumb is at: SliderState's own value
        // for the same value. Across and beyond each range, through every
        // stop and every point halfway between two.
        for ((range, steps) in listOf(
            0f..100f to 3, 0f..100f to 9, 0f..1f to 9, 0.1f..0.9f to 7, 0.1f..0.7f to 2,
            -10f..10f to 1, 0.3f..1.7f to 4, 10f..20f to 3, -1f..0f to 5, 0f..0.1f to 2,
        )) {
            val state = SliderState(range.start, steps, range)
            val eighths = (steps + 1) * 8
            for (i in -4..eighths + 4) {
                val value = range.start + (range.endInclusive - range.start) * i / eighths
                state.value = value
                assertEquals(state.value, StepSliderMath.snap(value, range, steps), "$value in $range / $steps")
            }
        }
    }

    @Test
    fun snapNeverTraps() {
        // Not a number: the start, where the readout begins.
        assertEquals(0f, StepSliderMath.snap(Float.NaN, 0f..100f, steps = 3))
        assertEquals(0f, StepSliderMath.snap(Float.NaN, 0f..100f, steps = 0))
        // The widest range a Float holds: its middle stop is 0.
        val widest = -Float.MAX_VALUE..Float.MAX_VALUE
        assertEquals(0f, StepSliderMath.snap(1f, widest, steps = 1))
        assertEquals(Float.MAX_VALUE, StepSliderMath.snap(Float.POSITIVE_INFINITY, widest, steps = 1))
        // Infinite ends have no stops to count: the value, in range.
        val endless = Float.NEGATIVE_INFINITY..Float.POSITIVE_INFINITY
        assertEquals(3f, StepSliderMath.snap(3f, endless, steps = 3))
        // As many stops as an Int counts.
        assertEquals(50f, StepSliderMath.snap(50f, 0f..100f, steps = Int.MAX_VALUE))
    }

    @Test
    fun stopsAreToldApartByTheirNumbers() {
        assertEquals(3L, StepSliderMath.stopIndex(30f, 0f..100f, steps = 9))
        assertEquals(3L, StepSliderMath.stopIndex(30.000002f, 0f..100f, steps = 9))
        assertEquals(0L, StepSliderMath.stopIndex(-5f, 0f..100f, steps = 9), "below the range")
        assertEquals(10L, StepSliderMath.stopIndex(500f, 0f..100f, steps = 9), "above it")
        assertEquals(0L, StepSliderMath.stopIndex(Float.NaN, 0f..100f, steps = 9))
        assertEquals(null, StepSliderMath.stopIndex(30f, 0f..100f, steps = 0), "continuous")
        assertEquals(null, StepSliderMath.stopIndex(5f, 5f..5f, steps = 3), "an empty range")
        assertEquals(null, StepSliderMath.stopIndex(5f, 0f..Float.NaN, steps = 3), "a range that is not a number")

        assertEquals(false, StepSliderMath.reachesAnotherStop(30f, 30.000002f, 0f..100f, steps = 9))
        assertEquals(false, StepSliderMath.reachesAnotherStop(40f, 50f, 0f..100f, steps = 3), "both nearest 50")
        assertEquals(true, StepSliderMath.reachesAnotherStop(30f, 40f, 0f..100f, steps = 9))
        assertEquals(false, StepSliderMath.reachesAnotherStop(30f, 40f, 0f..100f, steps = 0), "continuous")
    }

    @Test
    fun theNeutralToneHasNoAccent() {
        val scheme = lightColorScheme()
        assertEquals(scheme.onSurfaceVariant, M3EMetricTileStyle.accent(scheme, M3EMetricTone.Neutral))
        assertNotEquals(
            M3EMetricTileStyle.accent(scheme, M3EMetricTone.Secondary),
            M3EMetricTileStyle.accent(scheme, M3EMetricTone.Neutral),
        )
    }
}
