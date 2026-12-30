package com.m3e.uikit.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.width
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.BarChart
import androidx.compose.material.icons.rounded.Home
import androidx.compose.material.icons.rounded.Settings
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.hapticfeedback.HapticFeedback
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.assertIsSelected
import androidx.compose.ui.test.assertWidthIsEqualTo
import androidx.compose.ui.test.longClick
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.dp
import com.m3e.uikit.platform.M3EHapticsConfig
import com.m3e.uikit.shell.M3ENavDestination
import com.m3e.uikit.shell.M3EShellNavBar
import com.m3e.uikit.theme.M3ETheme
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

/**
 * The nav bar's tooltip (commit 8c913d4): a long press shows the
 * destination's tooltip, or its label, without selecting it; a tap selects.
 */
@OptIn(ExperimentalTestApi::class)
class M3EShellNavBarUiTest : UiTest() {

    private val destinations = listOf(
        M3ENavDestination("Home", Icons.Rounded.Home),
        M3ENavDestination("Stats", Icons.Rounded.BarChart, tooltip = "Statistics"),
        M3ENavDestination("Settings", Icons.Rounded.Settings),
    )

    private class RecordingHaptics : HapticFeedback {
        val played = mutableListOf<HapticFeedbackType>()
        override fun performHapticFeedback(hapticFeedbackType: HapticFeedbackType) {
            played += hapticFeedbackType
        }
    }

    /** Shows the bar on destination 0; returns the destinations it reported. */
    private fun ComposeUiTest.showBar(haptics: HapticFeedback = RecordingHaptics()): List<Int> {
        val selections = mutableListOf<Int>()
        var current by mutableIntStateOf(0)
        setContent {
            M3ETheme(useDynamicColor = false) {
                CompositionLocalProvider(LocalHapticFeedback provides haptics) {
                    M3EShellNavBar(
                        currentIndex = current,
                        destinations = destinations,
                        onDestinationSelected = {
                            selections += it
                            current = it
                        },
                    )
                }
            }
        }
        return selections
    }

    @Test
    fun longPressShowsTheTooltipWithoutSelecting() = runComposeUiTest {
        val selections = showBar()
        onNodeWithContentDescription("Stats").performTouchInput { longClick() }
        onNodeWithText("Statistics").assertExists()
        assertEquals(emptyList(), selections)
        onNodeWithContentDescription("Home").assertIsSelected()
    }

    @Test
    fun longPressWithoutATooltipShowsTheLabel() = runComposeUiTest {
        val selections = showBar()
        // No tooltip yet; then the long press shows Settings' label as one.
        onNodeWithText("Settings").assertDoesNotExist()
        onNodeWithContentDescription("Settings").performTouchInput { longClick() }
        onNodeWithText("Settings").assertExists()
        assertEquals(emptyList(), selections)
    }

    @Test
    fun tapSelects() = runComposeUiTest {
        val selections = showBar()
        onNodeWithContentDescription("Stats").performClick()
        assertEquals(listOf(1), selections)
        // Selected, it shows its label; tapping it again selects nothing new.
        onNodeWithContentDescription("Stats").assertIsSelected().performClick()
        assertEquals(listOf(1), selections)
    }

    @Test
    fun theTooltipPlaysTheLongPressHapticWhenTheKitsHapticsAreOn() = runComposeUiTest {
        val haptics = RecordingHaptics()
        showBar(haptics)
        onNodeWithContentDescription("Stats").performTouchInput { longClick() }
        onNodeWithText("Statistics").assertExists()
        assertTrue(HapticFeedbackType.LongPress in haptics.played, "played ${haptics.played}")
    }

    @Test
    fun theTooltipIsSilentWhenTheKitsHapticsAreOff() = runComposeUiTest {
        val haptics = RecordingHaptics()
        M3EHapticsConfig.enabled = false
        try {
            showBar(haptics)
            onNodeWithContentDescription("Stats").performTouchInput { longClick() }
            onNodeWithText("Statistics").assertExists()
            assertFalse(HapticFeedbackType.LongPress in haptics.played, "played ${haptics.played}")
        } finally {
            M3EHapticsConfig.enabled = true
        }
    }

    /** On a narrow window the current label is cut short; no destination is squeezed. */
    @Test
    fun aLabelTooLongForTheWindowLeavesTheOthersTheirRoom() = runComposeUiTest {
        setContent {
            M3ETheme(useDynamicColor = false) {
                Box(Modifier.width(220.dp)) {
                    M3EShellNavBar(
                        currentIndex = 0,
                        destinations = listOf(
                            M3ENavDestination("A very long destination", Icons.Rounded.Home),
                            M3ENavDestination("Stats", Icons.Rounded.BarChart),
                            M3ENavDestination("Settings", Icons.Rounded.Settings),
                        ),
                        onDestinationSelected = {},
                    )
                }
            }
        }
        onNodeWithContentDescription("Stats").assertWidthIsEqualTo(48.dp)
        onNodeWithContentDescription("Settings").assertWidthIsEqualTo(48.dp)
    }
}
