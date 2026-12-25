package com.m3e.uikit.ui

import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.semantics.SemanticsActions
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
    fun snapMovesAValueToTheNearestStop() {
        assertEquals(25f, StepSliderMath.snap(30f, 0f..100f, steps = 3))
        assertEquals(50f, StepSliderMath.snap(40f, 0f..100f, steps = 3))
        assertEquals(15f, StepSliderMath.snap(14f, 10f..20f, steps = 1))
        assertEquals(30f, StepSliderMath.snap(30f, 0f..100f, steps = 0), "continuous")
        assertEquals(5f, StepSliderMath.snap(5f, 5f..5f, steps = 3), "an empty range")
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
